-- Consulta 14: ¿Qué productos compró cada cliente, cuántas unidades adquirió y cuánto pagó por cada detalle de venta?
SELECT v.idventa,
       c.nombre_cliente,
       p.nombre_producto,
       d.cantidad,
       d.precio_unitario,
       d.cantidad * d.precio_unitario AS importe
FROM cliente_3fn c
INNER JOIN venta_3fn v
ON c.idcliente = v.idcliente
INNER JOIN detalle_venta_3fn d
ON v.idventa = d.idventa
INNER JOIN producto_3fn p
ON d.idproducto = p.idproducto
ORDER BY v.idventa, p.idproducto;
