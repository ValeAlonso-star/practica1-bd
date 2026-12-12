-- Consulta 02: ¿Cuáles son los productos del catálogo ordenados primero por color y después por nombre?
SELECT nombre_producto, color_producto
FROM producto_3fn
ORDER BY color_producto ASC,
         nombre_producto ASC;
