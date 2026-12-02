-- ¿Cuántas unidades se vendieron de cada color?
-- γ color_producto; sum(cantidad) → unidades (producto_3fn ⋈ detalle_venta_3fn)
SELECT p.color_producto, SUM(d.cantidad) AS unidades
FROM producto_3fn AS p
JOIN detalle_venta_3fn AS d USING (idproducto)
GROUP BY p.color_producto
ORDER BY p.color_producto;
