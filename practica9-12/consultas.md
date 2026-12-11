## Ejercicio 2.4. Edición de valores en lote

### Contexto y objetivo
A partir del esquema normalizado en 3FN de la Práctica 5 (`venta_3fn` y `detalle_venta_3fn`) en PostgreSQL (`practica1`), se implementó una transacción en lote para archivar en `detalle_venta_historico` los renglones correspondientes a ventas anteriores al `2026-11-12`[cite: 12, 13, 14].

### Sentencias SQL dentro de la transacción

```sql
CREATE TABLE IF NOT EXISTS detalle_venta_historico (
    idventa integer NOT NULL,
    idproducto integer NOT NULL,
    cantidad integer NOT NULL,
    precio_unitario numeric(12,2) NOT NULL,
    fecha_archivado timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (idventa, idproducto)
);

-- 1. Conteos ANTES de la transacción
SELECT
    (SELECT COUNT(*) FROM detalle_venta_3fn) AS activa_antes,
    (SELECT COUNT(*) FROM detalle_venta_historico) AS historica_antes,
    (SELECT COUNT(*) FROM detalle_venta_3fn) + (SELECT COUNT(*) FROM detalle_venta_historico) AS total_antes;

-- 2. Transacción en lote: INSERT desde consulta + UPDATE + DELETE con subconsulta
BEGIN;

INSERT INTO detalle_venta_historico (idventa, idproducto, cantidad, precio_unitario)
SELECT d.idventa, d.idproducto, d.cantidad, d.precio_unitario
FROM detalle_venta_3fn AS d
JOIN venta_3fn AS v ON v.idventa = d.idventa
WHERE v.fecha_venta < DATE '2026-11-12'
ON CONFLICT (idventa, idproducto) DO NOTHING;

UPDATE detalle_venta_historico
SET precio_unitario = precio_unitario
WHERE fecha_archivado >= CURRENT_DATE;

DELETE FROM detalle_venta_3fn
WHERE (idventa, idproducto) IN (
    SELECT idventa, idproducto
    FROM detalle_venta_historico
);

COMMIT;

-- 3. Conteos DESPUÉS de la transacción y verificación de integridad
SELECT
    (SELECT COUNT(*) FROM detalle_venta_3fn) AS activa_despues,
    (SELECT COUNT(*) FROM detalle_venta_historico) AS historica_despues,
    (SELECT COUNT(*) FROM detalle_venta_3fn) + (SELECT COUNT(*) FROM detalle_venta_historico) AS total_despues;

-- Comprobación de duplicados en histórica
SELECT idventa, idproducto, COUNT(*) AS veces
FROM detalle_venta_historico
GROUP BY idventa, idproducto
HAVING COUNT(*) > 1;
