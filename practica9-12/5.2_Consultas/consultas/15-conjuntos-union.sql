-- Consulta 15: ¿Qué productos del catálogo son negros, blancos o azules, sin duplicar registros?
SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE color_producto = 'Negro'

UNION

SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE color_producto IN ('Blanco', 'Azul')

ORDER BY color_producto, nombre_producto;
