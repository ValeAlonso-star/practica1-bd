-- Consulta 20: ¿Cuál es el importe promedio, mínimo y máximo de las ventas completas de Boutique Style?
SELECT COUNT(*) AS total_ventas,
       ROUND(AVG(total_venta), 2) AS promedio_venta,
       MIN(total_venta) AS venta_minima,
       MAX(total_venta) AS venta_maxima
FROM (
    SELECT idventa,
           SUM(cantidad * precio_unitario) AS total_venta
    FROM detalle_venta_3fn
    GROUP BY idventa
) AS resumen_ventas;
