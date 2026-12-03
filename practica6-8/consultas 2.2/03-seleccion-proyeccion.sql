\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Cuáles son los nombres de los productos negros?'
\echo 'Álgebra relacional: π nombre_producto (σ color_producto = ''Negro'' (producto_3fn))'
\echo '------------------------------------------------------------'
SELECT DISTINCT nombre_producto
FROM producto_3fn
WHERE color_producto = 'Negro'
ORDER BY nombre_producto;
