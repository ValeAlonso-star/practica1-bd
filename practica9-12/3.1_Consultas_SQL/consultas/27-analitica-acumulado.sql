-- Consulta 27: ¿Cómo se acumulan los ingresos de Boutique Style conforme al identificador de cada venta?
SELECT idventa,
       SUM(cantidad * precio_unitario) AS importe_venta,
       SUM(SUM(cantidad * precio_unitario)) OVER (
           ORDER BY idventa
           ROWS BETWEEN UNBOUNDED PRECEDING
           AND CURRENT ROW
       ) AS ingreso_acumulado
FROM detalle_venta_3fn
GROUP BY idventa
ORDER BY idventa;
