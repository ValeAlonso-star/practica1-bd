-- ¿Qué renglones registraron dos o más unidades vendidas?
-- σ cantidad >= 2 (detalle_venta_3fn)
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_3fn
WHERE cantidad >= 2
ORDER BY idventa;
