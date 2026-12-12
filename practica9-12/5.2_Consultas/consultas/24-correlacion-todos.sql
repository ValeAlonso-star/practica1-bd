-- Consulta 24: ¿Qué clientes han realizado compras en las que todos los productos adquiridos tienen un precio unitario menor o igual a $800?
SELECT c.idcliente, c.nombre_cliente
FROM cliente_3fn c
WHERE EXISTS (
    SELECT 1
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    WHERE v.idcliente = c.idcliente
)
AND NOT EXISTS (
    SELECT 1
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    WHERE v.idcliente = c.idcliente
    AND (
        d.precio_unitario > 800
        OR d.precio_unitario IS NULL
    )
)
ORDER BY c.idcliente;
