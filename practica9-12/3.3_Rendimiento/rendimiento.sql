-- Ejercicio 3.3 - Boutique Style
-- Ejecutar los bloques en orden en una base con detalle_venta_3fn poblada.
-- La tabla de prueba debe no existir al iniciar; no ejecutar el CREATE de nuevo sobre la tabla existente.
-- Ejecutar y capturar cada EXPLAIN por separado; conservar la misma sesion para BEGIN y ROLLBACK.

-- Generacion de datos
CREATE TABLE detalle_venta_rendimiento AS
SELECT d.idventa + g.n * 1000 AS idventa,
       d.idproducto, d.cantidad,
       CASE WHEN g.n % 100 = 0 THEN d.precio_unitario
            ELSE d.precio_unitario + 600 END AS precio_unitario
FROM detalle_venta_3fn d
CROSS JOIN generate_series(1, 10000) AS g(n);

ANALYZE detalle_venta_rendimiento;
SELECT COUNT(*) AS total_registros FROM detalle_venta_rendimiento;

-- Plan sin indice
EXPLAIN ANALYZE
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_rendimiento
WHERE precio_unitario BETWEEN 300 AND 800
ORDER BY precio_unitario;

-- Creacion del indice y estadisticas
CREATE INDEX idx_rendimiento_precio
ON detalle_venta_rendimiento (precio_unitario);
ANALYZE detalle_venta_rendimiento;
SELECT indexname, indexdef FROM pg_indexes
WHERE tablename = 'detalle_venta_rendimiento';

-- Plan con indice (primera medicion)
EXPLAIN ANALYZE
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_rendimiento
WHERE precio_unitario BETWEEN 300 AND 800
ORDER BY precio_unitario;

-- Filtro que no aprovecha el indice
EXPLAIN ANALYZE
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_rendimiento
WHERE precio_unitario + 0 BETWEEN 300 AND 800
ORDER BY precio_unitario;

-- Espacio
SELECT pg_size_pretty(pg_relation_size('detalle_venta_rendimiento')) AS espacio_tabla,
       pg_size_pretty(pg_relation_size('idx_rendimiento_precio')) AS espacio_indice,
       pg_size_pretty(pg_total_relation_size('detalle_venta_rendimiento')) AS espacio_total;

-- Insercion de prueba
BEGIN;
EXPLAIN ANALYZE
INSERT INTO detalle_venta_rendimiento
    (idventa, idproducto, cantidad, precio_unitario)
SELECT d.idventa + g.n * 1000, d.idproducto, d.cantidad, d.precio_unitario
FROM detalle_venta_3fn d
CROSS JOIN generate_series(10001, 11000) AS g(n);

-- Reversion y conteo
ROLLBACK;
SELECT COUNT(*) AS total_registros FROM detalle_venta_rendimiento;

-- Plan con indice (segunda medicion)
EXPLAIN ANALYZE
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_rendimiento
WHERE precio_unitario BETWEEN 300 AND 800
ORDER BY precio_unitario;
