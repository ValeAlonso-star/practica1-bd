-- Consulta 13: ¿Qué pares de productos diferentes tienen el mismo color?
SELECT p1.nombre_producto AS producto_1,
       p2.nombre_producto AS producto_2,
       p1.color_producto AS color
FROM producto_3fn p1
INNER JOIN producto_3fn p2
ON p1.color_producto = p2.color_producto
AND p1.idproducto < p2.idproducto
ORDER BY color, producto_1, producto_2;
