-- Consulta 01: ¿Qué colores de productos ofrece Boutique Style sin repetirlos?
SELECT DISTINCT color_producto
FROM producto_3fn
ORDER BY color_producto ASC;
