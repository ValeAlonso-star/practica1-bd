ROLLBACK;

SELECT json_build_object(
  'group', 'Boutique Style — Muestra Normalizada (3FN)',
  'relations', json_build_array(
    json_build_object(
      'name', 'cliente_3fn',
      'columns', json_build_array('idcliente', 'nombre_cliente', 'correo_cliente'),
      'rows', COALESCE((
        SELECT json_agg(json_build_array(c.idcliente, c.nombre_cliente, c.correo_cliente) ORDER BY c.idcliente)
        FROM (
          SELECT DISTINCT c.idcliente, c.nombre_cliente, c.correo_cliente
          FROM cliente_3fn c
          JOIN venta_3fn v ON v.idcliente = c.idcliente
          ORDER BY c.idcliente
          LIMIT 20
        ) c
      ), '[]'::json)
    ),
    json_build_object(
      'name', 'producto_3fn',
      'columns', json_build_array('idproducto', 'nombre_producto', 'color_producto'),
      'rows', COALESCE((
        SELECT json_agg(json_build_array(p.idproducto, p.nombre_producto, p.color_producto) ORDER BY p.idproducto)
        FROM (
          SELECT DISTINCT p.idproducto, p.nombre_producto, p.color_producto
          FROM producto_3fn p
          JOIN detalle_venta_3fn d ON d.idproducto = p.idproducto
          ORDER BY p.idproducto
          LIMIT 20
        ) p
      ), '[]'::json)
    ),
    json_build_object(
      'name', 'venta_3fn',
      'columns', json_build_array('idventa', 'fecha_venta', 'idcliente'),
      'rows', COALESCE((
        SELECT json_agg(json_build_array(v.idventa, v.fecha_venta, v.idcliente) ORDER BY v.idventa)
        FROM (
          SELECT v.idventa, v.fecha_venta, v.idcliente
          FROM venta_3fn v
          JOIN cliente_3fn c ON c.idcliente = v.idcliente
          ORDER BY v.idventa
          LIMIT 20
        ) v
      ), '[]'::json)
    ),
    json_build_object(
      'name', 'detalle_venta_3fn',
      'columns', json_build_array('idventa', 'idproducto', 'cantidad', 'precio_unitario'),
      'rows', COALESCE((
        SELECT json_agg(json_build_array(d.idventa, d.idproducto, d.cantidad, d.precio_unitario) ORDER BY d.idventa, d.idproducto)
        FROM (
          SELECT d.idventa, d.idproducto, d.cantidad, d.precio_unitario
          FROM detalle_venta_3fn d
          JOIN venta_3fn v ON v.idventa = d.idventa
          JOIN producto_3fn p ON p.idproducto = d.idproducto
          ORDER BY d.idventa, d.idproducto
          LIMIT 20
        ) d
      ), '[]'::json)
    )
  ),
  'queries', json_build_array(
    json_build_object(
      'name', 'Productos y cantidades vendidos',
      'query', 'π nombre_producto, cantidad (producto_3fn ⨝ detalle_venta_3fn)'
    )
  )
) AS grupo_relax;
