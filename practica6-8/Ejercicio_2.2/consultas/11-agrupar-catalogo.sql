-- ¿Cuántos productos distintos del catálogo hay por color?
-- γ color_producto; count(idproducto) → productos (producto_3fn)
SELECT color_producto, COUNT(idproducto) AS productos
FROM producto_3fn
GROUP BY color_producto
ORDER BY color_producto;
