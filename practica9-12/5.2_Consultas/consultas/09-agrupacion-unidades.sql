-- Consulta 09: ¿Qué productos han vendido dos o más unidades?
SELECT p.idproducto,
       p.nombre_producto,
       SUM(d.cantidad) AS unidades_vendidas
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
GROUP BY p.idproducto, p.nombre_producto
HAVING SUM(d.cantidad) >= 2
ORDER BY unidades_vendidas DESC, p.idproducto;
