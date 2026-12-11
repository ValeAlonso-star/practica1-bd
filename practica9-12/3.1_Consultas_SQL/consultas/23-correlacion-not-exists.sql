-- Consulta 23: ¿Qué productos no tienen ninguna venta con precio unitario superior a $600?
SELECT p.idproducto, p.nombre_producto
FROM producto_3fn p
WHERE NOT EXISTS (
    SELECT 1
    FROM detalle_venta_3fn d
    WHERE d.idproducto = p.idproducto
    AND d.precio_unitario > 600
)
ORDER BY p.idproducto;
