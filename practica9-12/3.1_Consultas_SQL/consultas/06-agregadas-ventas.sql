-- Consulta 06: ¿Cuántos detalles de venta tenemos, cuántas prendas se vendieron y cuánto dinero se obtuvo?
SELECT COUNT(*) AS total_registros,
       COUNT(precio_unitario) AS precios_registrados,
       SUM(cantidad) AS unidades_vendidas,
       SUM(cantidad * precio_unitario) AS ingresos_totales
FROM detalle_venta_3fn;
