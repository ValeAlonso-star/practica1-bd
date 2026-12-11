-- Consulta 10: ¿Qué colores generaron ingresos de al menos $1,000 considerando únicamente productos vendidos con precios unitarios de $500 o más?
SELECT p.color_producto,
       SUM(d.cantidad * d.precio_unitario) AS ingresos
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.precio_unitario >= 500
GROUP BY p.color_producto
HAVING SUM(d.cantidad * d.precio_unitario) >= 1000
ORDER BY ingresos DESC, p.color_producto;
