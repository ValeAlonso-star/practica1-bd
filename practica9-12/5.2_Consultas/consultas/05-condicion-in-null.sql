-- Consulta 05: ¿Qué productos son negros, blancos o azules y tienen un nombre registrado?
SELECT idproducto, nombre_producto, color_producto
FROM producto_3fn
WHERE color_producto IN ('Negro', 'Blanco', 'Azul')
AND nombre_producto IS NOT NULL
ORDER BY color_producto, nombre_producto;
