-- ¿Qué productos se vendieron a $550 o menos, en renglones de dos o más unidades, o cumplieron ambas condiciones?
-- Economicos = π idproducto (σ precio_unitario <= 550 (detalle_venta_3fn))
-- Multiples = π idproducto (σ cantidad >= 2 (detalle_venta_3fn))
-- Economicos ∪ Multiples
SELECT idproducto FROM detalle_venta_3fn WHERE precio_unitario <= 550
UNION
SELECT idproducto FROM detalle_venta_3fn WHERE cantidad >= 2
ORDER BY idproducto;
