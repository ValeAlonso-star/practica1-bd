-- Consulta 22: ¿Qué clientes realizaron alguna compra de dos o más unidades del mismo producto?
SELECT c.idcliente, c.nombre_cliente
FROM cliente_3fn c
WHERE EXISTS (
    SELECT 1
    FROM venta_3fn v
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    WHERE v.idcliente = c.idcliente
    AND d.cantidad >= 2
)
ORDER BY c.idcliente;
