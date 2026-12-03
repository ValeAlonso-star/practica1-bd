\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Qué productos se vendieron a $550 o menos y nunca aparecen en un renglón de dos o más unidades de la muestra?'
\echo 'Álgebra relacional:'
\echo '  Economicos = π idproducto (σ precio_unitario <= 550 (detalle_venta_3fn))'
\echo '  Multiples = π idproducto (σ cantidad >= 2 (detalle_venta_3fn))'
\echo '  Economicos - Multiples'
\echo '------------------------------------------------------------'
SELECT idproducto FROM detalle_venta_3fn WHERE precio_unitario <= 550
EXCEPT
SELECT idproducto FROM detalle_venta_3fn WHERE cantidad >= 2
ORDER BY idproducto;
