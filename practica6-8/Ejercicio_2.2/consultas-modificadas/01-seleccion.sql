\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Qué renglones registraron dos o más unidades vendidas?'
\echo 'Álgebra relacional: σ cantidad >= 2 (detalle_venta_3fn)'
\echo '------------------------------------------------------------'
SELECT idventa, idproducto, cantidad, precio_unitario
FROM detalle_venta_3fn
WHERE cantidad >= 2
ORDER BY idventa;
