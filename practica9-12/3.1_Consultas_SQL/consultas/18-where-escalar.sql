-- Consulta 18: ¿Qué productos se vendieron con un precio unitario superior al promedio general?
SELECT p.idproducto,
       p.nombre_producto,
       d.precio_unitario
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.precio_unitario > (
    SELECT AVG(precio_unitario)
    FROM detalle_venta_3fn
)
ORDER BY d.precio_unitario DESC;
