-- ¿Qué combinaciones posibles hay entre los clientes 1 y 2 y los productos azules?
-- Clientes = π idcliente (σ idcliente <= 2 (cliente_3fn))
-- Azules = π idproducto (σ color_producto = 'Azul' (producto_3fn))
-- Clientes cross join Azules
SELECT c.idcliente, p.idproducto
FROM cliente_3fn AS c CROSS JOIN producto_3fn AS p
WHERE c.idcliente <= 2 AND p.color_producto = 'Azul'
ORDER BY c.idcliente, p.idproducto;
