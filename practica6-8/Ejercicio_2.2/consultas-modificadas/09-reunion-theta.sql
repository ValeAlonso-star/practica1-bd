\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Qué productos se vendieron a un precio unitario menor que el registrado para el producto 10?'
\echo 'Álgebra relacional:'
\echo '  Referencia = π precio_unitario -> precio_ref (σ idproducto = 10 (detalle_venta_3fn))'
\echo '  π idproducto, precio_unitario, precio_ref (detalle_venta_3fn ⋈ precio_unitario < precio_ref Referencia)'
\echo '------------------------------------------------------------'
SELECT DISTINCT d.idproducto, d.precio_unitario, r.precio_ref
FROM detalle_venta_3fn AS d
JOIN (SELECT DISTINCT precio_unitario AS precio_ref
      FROM detalle_venta_3fn WHERE idproducto = 10) AS r
  ON d.precio_unitario < r.precio_ref
ORDER BY d.idproducto;
