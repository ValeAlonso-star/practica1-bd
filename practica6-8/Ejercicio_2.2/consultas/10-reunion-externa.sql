-- ¿Qué productos tiene el catálogo y en qué ventas de dos o más unidades aparecen, incluyendo los que carecen de una venta así?
-- Multiples = σ cantidad >= 2 (detalle_venta_3fn)
-- π idproducto, nombre_producto, idventa (producto_3fn ⟕ Multiples)
SELECT DISTINCT p.idproducto, p.nombre_producto, d.idventa
FROM producto_3fn AS p
LEFT JOIN detalle_venta_3fn AS d
  ON p.idproducto = d.idproducto AND d.cantidad >= 2
ORDER BY p.idproducto, d.idventa;
