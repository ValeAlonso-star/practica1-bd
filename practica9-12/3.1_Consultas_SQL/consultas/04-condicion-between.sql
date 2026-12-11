-- Consulta 04: ¿Qué detalles de venta tienen un precio unitario entre $300 y $800?
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_3fn
WHERE precio_unitario BETWEEN 300 AND 800
ORDER BY precio_unitario;
