-- Consulta 16: ¿Qué productos se vendieron con un precio unitario menor o igual a $600 y no aparecen en detalles de venta de dos o más unidades?
(
    SELECT idproducto, nombre_producto
    FROM producto_3fn

    INTERSECT

    SELECT p.idproducto, p.nombre_producto
    FROM producto_3fn p
    INNER JOIN detalle_venta_3fn d
    ON p.idproducto = d.idproducto
    WHERE d.precio_unitario <= 600
)

EXCEPT

SELECT p.idproducto, p.nombre_producto
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
WHERE d.cantidad >= 2

ORDER BY idproducto;
