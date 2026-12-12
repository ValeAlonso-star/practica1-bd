---

## Ejercicio 4.2 — Disparadores en `practica1` (PostgreSQL 18)

### 1. Disparador `BEFORE` de validación (`trg_validar_detalle_venta`)
- **Objeto y eventos:** `BEFORE INSERT OR UPDATE OF cantidad, precio ON detalle_venta FOR EACH ROW`.
- **Regla de negocio:** impide insertar o actualizar registros en `detalle_venta` si `cantidad` es nula o menor/igual que `0`, o si `precio` es nulo o negativo (`< 0`), lanzando una excepción (`RAISE EXCEPTION`) y abortando la operación antes de escribir en la tabla.
- **Condición de actuación:**
  - **Actúa:** cuando `cantidad <= 0` (o `NULL`) o `precio < 0` (o `NULL`).
  - **No actúa:** cuando `cantidad > 0` y `precio >= 0`, permitiendo el flujo normal (`RETURN NEW`).

### 2. Disparador `AFTER` de auditoría (`trg_auditar_detalle_venta`)
- **Objeto y eventos:** `AFTER INSERT OR UPDATE OR DELETE ON detalle_venta FOR EACH ROW`.
- **Registro en `auditoria_cambios`:** almacena `tabla_afectada` (`TG_TABLE_NAME`), `operacion` (`TG_OP`), `usuario_bd` (`current_user`), `fecha_evento` (`clock_timestamp()`), `datos_anteriores` (`to_jsonb(OLD)`) y `datos_nuevos` (`to_jsonb(NEW)`).
- **Condición de actuación:**
  - **Actúa:** tras cada `INSERT`, `UPDATE` o `DELETE` efectivo sobre una fila de `detalle_venta`.
  - **No actúa:** en consultas `SELECT` ni cuando el disparador está deshabilitado (`DISABLE TRIGGER`).

### 3. Disparador de dato derivado (`trg_actualizar_total_venta`)
- **Objeto y eventos:** `AFTER INSERT OR UPDATE OR DELETE ON detalle_venta FOR EACH ROW`.
- **Cálculo:** recalcula `venta.total` como `COALESCE(SUM(cantidad * precio), 0)` sobre `detalle_venta` para la `idventa` afectada.
- **Justificación:** mantener `venta.total` materializado agiliza consultas y reportes de ventas evitando sumar renglones en cada lectura y conservando la consistencia dentro de la misma transacción.

### 4. Granularidad e impacto ante 100,000 activaciones
- Al ejecutarse por fila (`FOR EACH ROW`), 100,000 activaciones implican 100,000 llamadas a funciones PL/pgSQL, mayor escritura de WAL y de registros de auditoría, y actualizaciones repetidas sobre `venta` (con posible contención si varias filas corresponden a la misma `idventa`).
- En cargas masivas de gran volumen, conviene evaluar deshabilitar temporalmente disparadores no críticos durante la carga y ejecutar validaciones, auditoría o recálculo de `venta.total` de forma controlada al finalizar.

### 5. Scripts SQL

```sql
-- 1) Disparador BEFORE de validación en detalle_venta
CREATE OR REPLACE FUNCTION fn_validar_detalle_venta()
RETURNS trigger
LANGUAGE plpgsql
AS $$ BEGIN IF NEW.cantidad IS NULL OR NEW.cantidad <= 0 THEN RAISE EXCEPTION 'Regla de negocio violada: la cantidad en detalle_venta debe ser mayor que 0 (recibido: \%)', NEW.cantidad; END IF;      IF NEW.precio IS NULL OR NEW.precio < 0 THEN RAISE EXCEPTION 'Regla de negocio violada: el precio en detalle_venta no puede ser negativo (recibido: \%)', NEW.precio; END IF;      RETURN NEW; END; $$;

CREATE TRIGGER trg_validar_detalle_venta
BEFORE INSERT OR UPDATE OF cantidad, precio ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION fn_validar_detalle_venta();

-- 2) Tabla y disparador AFTER de auditoría en detalle_venta
CREATE TABLE IF NOT EXISTS auditoria_cambios (
    id_auditoria SERIAL PRIMARY KEY,
    tabla_afectada text NOT NULL,
    operacion text NOT NULL,
    usuario_bd text NOT NULL DEFAULT current_user,
    fecha_evento timestamptz NOT NULL DEFAULT clock_timestamp(),
    datos_anteriores jsonb,
    datos_nuevos jsonb
);

CREATE OR REPLACE FUNCTION fn_auditar_detalle_venta()
RETURNS trigger
LANGUAGE plpgsql
AS $$ BEGIN IF TG_OP = 'INSERT' THEN INSERT INTO auditoria_cambios ( tabla_afectada, operacion, usuario_bd, fecha_evento, datos_anteriores, datos_nuevos ) VALUES ( TG_TABLE_NAME, TG_OP, current_user, clock_timestamp(), NULL, to_jsonb(NEW) ); RETURN NEW; ELSIF TG_OP = 'UPDATE' THEN INSERT INTO auditoria_cambios ( tabla_afectada, operacion, usuario_bd, fecha_evento, datos_anteriores, datos_nuevos ) VALUES ( TG_TABLE_NAME, TG_OP, current_user, clock_timestamp(), to_jsonb(OLD), to_jsonb(NEW) ); RETURN NEW; ELSIF TG_OP = 'DELETE' THEN INSERT INTO auditoria_cambios ( tabla_afectada, operacion, usuario_bd, fecha_evento, datos_anteriores, datos_nuevos ) VALUES ( TG_TABLE_NAME, TG_OP, current_user, clock_timestamp(), to_jsonb(OLD), NULL ); RETURN OLD; END IF; RETURN NULL; END; $$;

CREATE TRIGGER trg_auditar_detalle_venta
AFTER INSERT OR UPDATE OR DELETE ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION fn_auditar_detalle_venta();

-- 3) Disparador de dato derivado (actualización de venta.total)
CREATE OR REPLACE FUNCTION fn_actualizar_total_venta()
RETURNS trigger
LANGUAGE plpgsql
AS $$ DECLARE v_idventa integer; BEGIN IF TG_OP = 'DELETE' THEN v_idventa := OLD.idventa; ELSE v_idventa := NEW.idventa; END IF;      UPDATE venta SET total = COALESCE(( SELECT SUM(cantidad * precio) FROM detalle_venta WHERE idventa = v_idventa ), 0) WHERE idventa = v_idventa;      IF TG_OP = 'DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF; END; $$;

CREATE TRIGGER trg_actualizar_total_venta
AFTER INSERT OR UPDATE OR DELETE ON detalle_venta
FOR EACH ROW
EXECUTE FUNCTION fn_actualizar_total_venta();

-- Pruebas de verificación (revertidas con ROLLBACK)
BEGIN;

INSERT INTO cliente (idcliente, nombre, apellidos, correo)
VALUES (9999, 'Prueba', 'General', 'prueba.general@ejemplo.com');

INSERT INTO venta (idventa, idcliente, fecha, total, fecha_entrega)
VALUES (9999, 9999, CURRENT_DATE, 0, NULL);

INSERT INTO producto (idproducto, nombre, precio, stock, color)
VALUES (9999, 'Camisa Prueba', 100.00, 50, 'Negro');

-- Caso válido: valida, inserta, audita y actualiza venta.total a 200.00
INSERT INTO detalle_venta (idventa, idproducto, cantidad, precio)
VALUES (9999, 9999, 2, 100.00);

SELECT idventa, total FROM venta WHERE idventa = 9999;
SELECT id_auditoria, tabla_afectada, operacion, usuario_bd, fecha_evento, datos_nuevos
FROM auditoria_cambios
ORDER BY id_auditoria DESC
LIMIT 2;

-- Caso inválido: debe lanzar excepción P0001 por cantidad <= 0
INSERT INTO detalle_venta (idventa, idproducto, cantidad, precio)
VALUES (9999, 9999, 0, 100.00);

ROLLBACK;
