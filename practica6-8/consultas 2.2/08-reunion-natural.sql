\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Qué venta, cliente y nombre corresponden a los renglones de dos o más unidades?'
\echo 'Álgebra relacional:'
\echo '  Multiples = σ cantidad >= 2 (detalle_venta_3fn)'
\echo '  π idventa, idcliente, nombre_cliente ((Multiples ⋈ venta_3fn) ⋈ cliente_3fn)'
\echo '------------------------------------------------------------'
SELECT DISTINCT v.idventa, v.idcliente, c.nombre_cliente
FROM detalle_venta_3fn AS d
JOIN venta_3fn AS v USING (idventa)
JOIN cliente_3fn AS c USING (idcliente)
WHERE d.cantidad >= 2
ORDER BY v.idventa;
