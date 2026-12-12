-- Consulta 03: ¿Qué productos del catálogo son blusas?
SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE nombre_producto LIKE 'Blusa%'
ORDER BY nombre_producto;
