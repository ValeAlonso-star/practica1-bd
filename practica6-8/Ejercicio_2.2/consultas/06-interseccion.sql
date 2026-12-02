-- ¿Qué productos aparecen tanto entre los vendidos a $550 o menos como entre los vendidos en renglones de dos o más unidades?
-- Economicos = π idproducto (σ precio_unitario <= 550 (detalle_venta_3fn))
-- Multiples = π idproducto (σ cantidad >= 2 (detalle_venta_3fn))
-- Economicos ∩ Multiples
SELECT idproducto FROM detalle_venta_3fn WHERE precio_unitario <= 550
INTERSECT
SELECT idproducto FROM detalle_venta_3fn WHERE cantidad >= 2
ORDER BY idproducto;
