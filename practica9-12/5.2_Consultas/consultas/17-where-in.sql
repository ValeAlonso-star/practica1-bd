-- Consulta 17: ¿Qué clientes han comprado productos de color negro?
SELECT idcliente, nombre_cliente
FROM cliente_3fn
WHERE idcliente IN (
    SELECT v.idcliente
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    INNER JOIN producto_3fn p
    ON d.idproducto = p.idproducto
    WHERE p.color_producto = 'Negro'
)
ORDER BY idcliente;
