-- Consulta 07: ¿Cuál es el precio promedio, mínimo y máximo de los productos vendidos, y cuál es el promedio de precio en los detalles con más de una unidad?
SELECT ROUND(AVG(precio_unitario), 2) AS precio_promedio,
       MIN(precio_unitario) AS precio_minimo,
       MAX(precio_unitario) AS precio_maximo,
       ROUND(AVG(CASE WHEN cantidad > 1
           THEN precio_unitario END), 2) AS promedio_compra_multiple
FROM detalle_venta_3fn;
