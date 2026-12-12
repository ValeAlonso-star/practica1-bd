-- Consulta 25: ¿Qué clientes han realizado compras cuyo gasto total supera los $800?
WITH gastos_clientes AS (
    SELECT c.idcliente,
           c.nombre_cliente,
           SUM(d.cantidad * d.precio_unitario) AS gasto_total
    FROM cliente_3fn c
    INNER JOIN venta_3fn v
    ON c.idcliente = v.idcliente
    INNER JOIN detalle_venta_3fn d
    ON v.idventa = d.idventa
    GROUP BY c.idcliente, c.nombre_cliente
)
SELECT idcliente, nombre_cliente, gasto_total
FROM gastos_clientes
WHERE gasto_total > 800
ORDER BY gasto_total DESC, idcliente;
