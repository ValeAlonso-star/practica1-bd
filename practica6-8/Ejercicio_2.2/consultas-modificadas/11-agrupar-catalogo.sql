\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Cuántos productos distintos del catálogo hay por color?'
\echo 'Álgebra relacional: γ color_producto; count(idproducto) -> productos (producto_3fn)'
\echo '------------------------------------------------------------'
SELECT color_producto, COUNT(idproducto) AS productos
FROM producto_3fn
GROUP BY color_producto
ORDER BY color_producto;
