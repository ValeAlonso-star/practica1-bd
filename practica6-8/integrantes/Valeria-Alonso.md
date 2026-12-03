# Trabajo por integrante — Práctica 6–8

* **Integrante:** Valeria Elide Alonso Peña

---

## 1. Consultas propias

### Consulta 1: Reunión externa izquierda y proyección
* **Pregunta:** ¿Qué productos existen en el catálogo y en qué identificadores de venta aparecen con un precio unitario mayor o igual a $500, incluyendo productos sin ventas que cumplan esa condición?
* **Expresión en álgebra relacional:**
  ```text
  Altos = σ precio_unitario >= 500 (detalle_venta_3fn)
  π idproducto, nombre_producto, idventa (producto_3fn ⟕ Altos)
  ```
* **Sentencia SQL:**
  ```sql
  SELECT p.idproducto, p.nombre_producto, a.idventa
  FROM producto_3fn AS p
  LEFT JOIN (
      SELECT idventa, idproducto
      FROM detalle_venta_3fn
      WHERE precio_unitario >= 500
  ) AS a ON p.idproducto = a.idproducto
  ORDER BY p.idproducto, a.idventa;
  ```
* **Captura de RelaX:**

  ![Consulta 1 en RelaX](./ValeriaAlonso-consulta1.png)

---
### Consulta 2: Selección, reunión natural y proyección
* **Pregunta:** ¿Qué nombres de clientes y fechas de venta corresponden a ventas realizadas a partir del `'2026-11-11'`?
* **Expresión en álgebra relacional:**
  ```text
  π nombre_cliente, fecha (
    (σ fecha >= '2026-11-11' (venta_3fn)) ⋈ cliente_3fn
  )
  ```
* **Sentencia SQL:**
  ```sql
  SELECT c.nombre_cliente, v.fecha
  FROM venta_3fn AS v
  JOIN cliente_3fn AS c ON v.idcliente = c.idcliente
  WHERE v.fecha >= '2026-11-11'
  ORDER BY v.fecha, c.nombre_cliente;
  ```
* **Captura de RelaX:**

  ![Consulta 2 en RelaX](./ValeriaAlonso-consulta2.png)

---

### Consulta 3: División relacional
* **Pregunta:** ¿Qué cantidades por renglón (`cantidad`) se registraron para todos los productos de color `'Negro'`?
* **Expresión en álgebra relacional:**
  ```text
  CantidadesProductos = π cantidad, idproducto (detalle_venta_3fn)
  Negros = π idproducto (σ color_producto = 'Negro' (producto_3fn))
  CantidadesProductos ÷ Negros
  ```
* **Sentencia SQL:**
  ```sql
  SELECT DISTINCT dv.cantidad
  FROM detalle_venta_3fn AS dv
  WHERE NOT EXISTS (
      SELECT 1
      FROM producto_3fn AS p
      WHERE p.color_producto = 'Negro'
        AND NOT EXISTS (
            SELECT 1
            FROM detalle_venta_3fn AS dv2
            WHERE dv2.cantidad = dv.cantidad
              AND dv2.idproducto = p.idproducto
        )
  )
  ORDER BY dv.cantidad;
  ```
* **Captura de RelaX:**

  ![Consulta 3 en RelaX](./ValeriaAlonso-consulta3.png)

---

## 2. Explicación de una descomposición de la Parte 1

Al normalizar el esquema hacia Tercera Forma Normal (3FN), separé la información que antes estaba mezclada en relaciones independientes (`cliente_3fn`, `producto_3fn`, `venta_3fn` y `detalle_venta_3fn`). Por ejemplo, al aislar `producto_3fn` con los atributos `idproducto`, `nombre_producto` y `color_producto`, evito repetir el nombre y el color del producto en cada renglón de venta y elimino dependencias innecesarias respecto al identificador de la venta; así, si se actualiza algún dato del producto o se agrega una venta nueva, la información se mantiene consistente sin duplicación ni anomalías.