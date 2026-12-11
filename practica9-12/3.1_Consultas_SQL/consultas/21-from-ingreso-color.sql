-- Consulta 21: ¿Cuánto ingreso genera en promedio cada producto vendido, según su color?
SELECT color_producto,
       COUNT(*) AS productos_vendidos,
       SUM(ingreso_producto) AS ingreso_total,
       ROUND(AVG(ingreso_producto), 2) AS ingreso_promedio
FROM (
    SELECT p.idproducto,
           p.color_producto,
           SUM(d.cantidad * d.precio_unitario)
           AS ingreso_producto
    FROM producto_3fn p
    INNER JOIN detalle_venta_3fn d
    ON p.idproducto = d.idproducto
    GROUP BY p.idproducto, p.color_producto
) AS resumen_productos
GROUP BY color_producto
ORDER BY ingreso_promedio DESC, color_producto;
