-- ¿Cuáles son los nombres de los productos negros?
-- π nombre_producto (σ color_producto = 'Negro' (producto_3fn))
SELECT DISTINCT nombre_producto
FROM producto_3fn
WHERE color_producto = 'Negro'
ORDER BY nombre_producto;
