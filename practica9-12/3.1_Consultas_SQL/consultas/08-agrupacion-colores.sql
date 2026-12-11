-- Consulta 08: ¿Qué colores tienen dos o más productos diferentes en el catálogo?
SELECT color_producto,
       COUNT(*) AS total_productos
FROM producto_3fn
GROUP BY color_producto
HAVING COUNT(*) >= 2
ORDER BY total_productos DESC, color_producto;
