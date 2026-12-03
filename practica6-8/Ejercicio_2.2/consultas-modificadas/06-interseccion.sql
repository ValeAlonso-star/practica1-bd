\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Qué productos aparecen tanto entre los vendidos a $550 o menos como entre los vendidos en renglones de dos o más unidades?'
\echo 'Álgebra relacional:'
\echo '  Economicos = π idproducto (σ precio_unitario <= 550 (detalle_venta_3fn))'
\echo '  Multiples = π idproducto (σ cantidad >= 2 (detalle_venta_3fn))'
\echo '  Economicos ∩ Multiples'
\echo '------------------------------------------------------------'
SELECT idproducto FROM detalle_venta_3fn WHERE precio_unitario <= 550
INTERSECT
SELECT idproducto FROM detalle_venta_3fn WHERE cantidad >= 2
ORDER BY idproducto;
