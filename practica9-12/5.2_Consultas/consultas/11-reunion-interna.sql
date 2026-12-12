-- Consulta 11: ¿Qué productos aparecen en detalles de venta de dos o más unidades?
SELECT p.idproducto,
       p.nombre_producto,
       d.idventa,
       d.cantidad
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
AND d.cantidad >= 2
ORDER BY p.idproducto;
