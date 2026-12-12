-- Consulta 26: ¿Qué posición ocupa cada producto según la cantidad de unidades vendidas?
SELECT p.idproducto,
       p.nombre_producto,
       SUM(d.cantidad) AS unidades_vendidas,
       DENSE_RANK() OVER (
           ORDER BY SUM(d.cantidad) DESC
       ) AS posicion
FROM producto_3fn p
INNER JOIN detalle_venta_3fn d
ON p.idproducto = d.idproducto
GROUP BY p.idproducto, p.nombre_producto
ORDER BY posicion, p.idproducto;
