# Trabajo por integrante — Práctica 6–8

* **Integrante:** Evelyn Yamilet Pérez Mateos

---

## 1. Consultas propias

### Consulta 1: Selección, proyección y reunión natural
* **Pregunta:** ¿Qué fechas de venta y nombres de productos corresponden a compras realizadas por el cliente con identificador 1?
* **Expresión en álgebra relacional:**
  ```text
  π fecha_venta, nombre_producto (
    (σ idcliente = 1 (venta_3fn)) ⋈ detalle_venta_3fn ⋈ producto_3fn
  )
  ```
* **Sentencia SQL:**
  ```sql
  SELECT DISTINCT v.fecha_venta, p.nombre_producto
  FROM venta_3fn AS v
  JOIN detalle_venta_3fn AS d USING (idventa)
  JOIN producto_3fn AS p USING (idproducto)
  WHERE v.idcliente = 1
  ORDER BY v.fecha_venta, p.nombre_producto;
  ```

---

### Consulta 2: Reunión externa izquierda
* **Pregunta:** ¿Qué clientes registrados existen en el catálogo y en qué identificadores de venta han participado, incluyendo a los clientes que aún no registran ninguna venta?
* **Expresión en álgebra relacional:**
  ```text
  π idcliente, nombre_cliente, idventa (
    cliente_3fn ⟕ venta_3fn
  )
  ```
* **Sentencia SQL:**
  ```sql
  SELECT c.idcliente, c.nombre_cliente, v.idventa
  FROM cliente_3fn AS c
  LEFT JOIN venta_3fn AS v USING (idcliente)
  ORDER BY c.idcliente, v.idventa;
  ```

---

### Consulta 3: División
* **Pregunta:** ¿Qué identificadores de venta incluyen todos los productos de color `'Negro'` registrados en el catálogo?
* **Expresión en álgebra relacional:**
  ```text
  VentasProductos = π idventa, idproducto (detalle_venta_3fn)
  Negros = π idproducto (σ color_producto = 'Negro' (producto_3fn))
  VentasProductos ÷ Negros
  ```
* **Sentencia SQL:**
  ```sql
  SELECT DISTINCT dv.idventa
  FROM detalle_venta_3fn AS dv
  WHERE NOT EXISTS (
      SELECT 1
      FROM producto_3fn AS p
      WHERE p.color_producto = 'Negro'
        AND NOT EXISTS (
            SELECT 1
            FROM detalle_venta_3fn AS dv2
            WHERE dv2.idventa = dv.idventa
              AND dv2.idproducto = p.idproducto
        )
  )
  ORDER BY dv.idventa;
  ```

---

## 2. Explicación de una descomposición de la Parte 1

En la relación inicial sin normalizar, los datos de la venta, del cliente y del producto convivían en una misma estructura, lo que provocaba repetición de información y dependencias transitivas: el identificador de la venta determinaba al cliente, y el identificador del cliente determinaba los atributos propios de esa persona (como su nombre o correo), mientras que el identificador del producto determinaba sus propios atributos.

Al descomponer el esquema hacia Tercera Forma Normal (3FN), separamos cada entidad en su propia relación (`cliente_3fn`, `producto_3fn`, `venta_3fn` y `detalle_venta_3fn`), conservando las claves y relaciones necesarias para reconstruir la información sin pérdida (*lossless join*) y respetando las dependencias funcionales. Con esto evitamos duplicar datos en cada venta y reducimos anomalías al insertar, modificar o eliminar registros.
