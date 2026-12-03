\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Qué colores distintos hay en el catálogo?'
\echo 'Álgebra relacional: π color_producto (producto_3fn)'
\echo '------------------------------------------------------------'
SELECT DISTINCT color_producto
FROM producto_3fn
ORDER BY color_producto;
