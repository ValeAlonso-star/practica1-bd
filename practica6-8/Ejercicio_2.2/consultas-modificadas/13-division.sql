\echo ''
\echo '============================================================'
\echo 'Pregunta: ¿Qué cantidades por renglón se registraron para todos los productos azules?'
\echo 'Álgebra relacional:'
\echo '  Pares = π cantidad, idproducto (detalle_venta_3fn)'
\echo '  Azules = π idproducto (σ color_producto = ''Azul'' (producto_3fn))'
\echo '  Pares ÷ Azules'
\echo '------------------------------------------------------------'
SELECT DISTINCT d.cantidad
FROM detalle_venta_3fn AS d
WHERE NOT EXISTS (
    SELECT 1 FROM producto_3fn AS p
    WHERE p.color_producto = 'Azul'
      AND NOT EXISTS (
          SELECT 1 FROM detalle_venta_3fn AS v
          WHERE v.cantidad = d.cantidad AND v.idproducto = p.idproducto
      )
)
ORDER BY d.cantidad;
