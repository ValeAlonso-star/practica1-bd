## Ejercicio 4.3 — Procedimientos almacenados en `practica1` (PostgreSQL 18)

### 1. Procedimientos implementados (`PL/pgSQL`)
- **`sp_registrar_venta_item(p_idventa, p_idproducto, p_cantidad)`:** recibe parámetros, valida que `p_cantidad > 0`, que existan la venta y el producto y que haya `stock` suficiente; inserta en `detalle_venta`, descuenta `producto.stock` y actualiza `venta.total` (tocando `detalle_venta`, `producto` y `venta`). Si algo falla, lanza `RAISE EXCEPTION` (`P0001`) con un mensaje descriptivo y revierte/aborta la operación sin dejar cambios parciales.
- **`sp_cancelar_venta(p_idventa)`:** valida que exista la venta, devuelve el `stock` a `producto` a partir de `detalle_venta`, elimina los renglones de esa venta en `detalle_venta` y pone `venta.total = 0`.

### 2. Pruebas de llamada exitosa y llamada rechazada (conteos antes y después)
- **Llamada exitosa (`CALL sp_registrar_venta_item(9901, 9901, 3)`):** con `stock` inicial de `10`, `0` renglones en `detalle_venta` y `total = 0` en `venta`, pasa a `1` renglón en `detalle_venta`, `stock = 7` y `total = 750.00` (a `250.00` c/u).
- **Llamada rechazada (`CALL sp_registrar_venta_item(9902, 9902, 20)`):** con `stock` de `5`, `0` renglones y `total = 0`, es rechazada con `ERROR: Operación rechazada: stock insuficiente para idproducto = 9902 (disponible: 5, solicitado: 20)` (`Estado SQL: P0001`), manteniendo `0` renglones en `detalle_venta`, `stock = 5` y `total = 0`.

### 3. Portabilidad del lenguaje procedural (PL/pgSQL vs. MySQL)
- El código procedural en **PL/pgSQL** no es directamente portable a **MySQL**: cambia la cabecera y delimitadores (`CREATE OR REPLACE PROCEDURE ... LANGUAGE plpgsql` y `$$` frente a `DELIMITER //` y `CREATE PROCEDURE ... BEGIN ... END //`), la forma de lanzar errores (`RAISE EXCEPTION` frente a `SIGNAL SQLSTATE ... SET MESSAGE_TEXT = ...`), la detección de filas (`IF NOT FOUND` frente a `ROW_COUNT()` / `FOUND_ROWS()` o `DECLARE CONTINUE/EXIT HANDLER`) y expresiones/funciones propias de PostgreSQL.

### 4. Scripts SQL del Ejercicio 4.3

```sql
CREATE OR REPLACE PROCEDURE sp_registrar_venta_item(
    IN p_idventa integer,
    IN p_idproducto integer,
    IN p_cantidad integer
)
LANGUAGE plpgsql
AS $$ DECLARE v_precio numeric(10,2); v_stock integer; v_existe_venta boolean; BEGIN IF p_cantidad IS NULL OR p_cantidad <= 0 THEN RAISE EXCEPTION 'Operación rechazada: la cantidad debe ser mayor que 0 (recibido: \%)', p_cantidad; END IF;      SELECT EXISTS(SELECT 1 FROM venta WHERE idventa = p_idventa) INTO v_existe_venta;      IF NOT v_existe_venta THEN RAISE EXCEPTION 'Operación rechazada: no existe la venta con idventa = \%', p_idventa; END IF;      SELECT precio, stock INTO v_precio, v_stock FROM producto WHERE idproducto = p_idproducto;      IF NOT FOUND THEN RAISE EXCEPTION 'Operación rechazada: no existe el producto con idproducto = \%', p_idproducto; END IF;      IF v_stock IS NULL OR v_stock < p_cantidad THEN RAISE EXCEPTION 'Operación rechazada: stock insuficiente para idproducto = \% (disponible: \%, solicitado: \%)', p_idproducto, COALESCE(v_stock, 0), p_cantidad; END IF;      INSERT INTO detalle_venta (idventa, idproducto, cantidad, precio) VALUES (p_idventa, p_idproducto, p_cantidad, v_precio);      UPDATE producto SET stock = stock - p_cantidad WHERE idproducto = p_idproducto;      UPDATE venta SET total = COALESCE(( SELECT SUM(cantidad * precio) FROM detalle_venta WHERE idventa = p_idventa ), 0) WHERE idventa = p_idventa; END; $$;

CREATE OR REPLACE PROCEDURE sp_cancelar_venta(
    IN p_idventa integer
)
LANGUAGE plpgsql
AS $$ DECLARE v_existe_venta boolean; BEGIN SELECT EXISTS(SELECT 1 FROM venta WHERE idventa = p_idventa) INTO v_existe_venta;      IF NOT v_existe_venta THEN RAISE EXCEPTION 'Operación rechazada: no existe la venta con idventa = \%', p_idventa; END IF;      UPDATE producto p SET stock = p.stock + d.cantidad FROM detalle_venta d WHERE d.idventa = p_idventa AND d.idproducto = p.idproducto;      DELETE FROM detalle_venta WHERE idventa = p_idventa;      UPDATE venta SET total = 0 WHERE idventa = p_idventa; END; $$;

-- Prueba exitosa con conteos antes y después
BEGIN;

INSERT INTO cliente (idcliente, nombre, apellidos, correo)
VALUES (9901, 'Ana', 'López', 'ana.lopez@ejemplo.com')
ON CONFLICT (idcliente) DO NOTHING;

INSERT INTO venta (idventa, idcliente, fecha, total, fecha_entrega)
VALUES (9901, 9901, CURRENT_DATE, 0, NULL)
ON CONFLICT (idventa) DO NOTHING;

INSERT INTO producto (idproducto, nombre, precio, stock, color)
VALUES (9901, 'Sudadera Básica', 250.00, 10, 'Negro')
ON CONFLICT (idproducto) DO NOTHING;

SELECT
    (SELECT COUNT(*) FROM detalle_venta WHERE idventa = 9901) AS det_antes,
    (SELECT stock FROM producto WHERE idproducto = 9901) AS stock_antes,
    (SELECT total FROM venta WHERE idventa = 9901) AS total_antes;

CALL sp_registrar_venta_item(9901, 9901, 3);

SELECT
    (SELECT COUNT(*) FROM detalle_venta WHERE idventa = 9901) AS det_despues_ok,
    (SELECT stock FROM producto WHERE idproducto = 9901) AS stock_despues_ok,
    (SELECT total FROM venta WHERE idventa = 9901) AS total_despues_ok;

ROLLBACK;

-- Prueba rechazada con conteos antes y después
BEGIN;

INSERT INTO cliente (idcliente, nombre, apellidos, correo)
VALUES (9902, 'Luis', 'Martínez', 'luis.martinez@ejemplo.com')
ON CONFLICT (idcliente) DO NOTHING;

INSERT INTO venta (idventa, idcliente, fecha, total, fecha_entrega)
VALUES (9902, 9902, CURRENT_DATE, 0, NULL)
ON CONFLICT (idventa) DO NOTHING;

INSERT INTO producto (idproducto, nombre, precio, stock, color)
VALUES (9902, 'Gorra Clásica', 150.00, 5, 'Azul')
ON CONFLICT (idproducto) DO NOTHING;

SELECT
    (SELECT COUNT(*) FROM detalle_venta WHERE idventa = 9902) AS det_antes_err,
    (SELECT stock FROM producto WHERE idproducto = 9902) AS stock_antes_err,
    (SELECT total FROM venta WHERE idventa = 9902) AS total_antes_err;

CALL sp_registrar_venta_item(9902, 9902, 20);

ROLLBACK;
