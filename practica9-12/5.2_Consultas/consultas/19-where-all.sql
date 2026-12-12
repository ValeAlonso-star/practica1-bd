-- Consulta 19: ¿Qué productos se vendieron a un precio superior al de todos los productos negros vendidos?
SELECT p.idproducto,
       p.nombre_producto,
       d.precio_unitario
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.precio_unitario > ALL (
    SELECT d2.precio_unitario
    FROM detalle_venta_3fn d2
    INNER JOIN producto_3fn p2
    ON d2.idproducto = p2.idproducto
    WHERE p2.color_producto = 'Negro'
    AND d2.precio_unitario IS NOT NULL
)
ORDER BY d.precio_unitario DESC;
