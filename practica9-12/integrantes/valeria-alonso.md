# Trabajo Individual — Consultas SQL, Álgebra/Cálculo Relacional y Disparadores

**Integrante:** Valeria Elide Alonso Peña  
**Base de datos:** `boutique_style`  

---

## 1. Consultas propias

### Consulta 01 *(Subconsulta correlacionada)*

- **Pregunta:** ¿Qué ventas incluyen algún producto cuya `cantidad` vendida supera el promedio de unidades vendidas para ese mismo producto?
- **Justificación de correlación:** La subconsulta interior calcula el promedio (`AVG(d2.cantidad)`) filtrando por `d2.idproducto = d.idproducto`, por lo que depende directamente de cada fila evaluada en la consulta externa.
- **Consulta SQL:**
  ```sql
  SELECT v.idventa,
         v.fecha,
         c.nombre_cliente,
         p.nombre_producto,
         d.cantidad
  FROM venta_3fn v
  INNER JOIN cliente_3fn c ON c.idcliente = v.idcliente
  INNER JOIN detalle_venta_3fn d ON d.idventa = v.idventa
  INNER JOIN producto_3fn p ON p.idproducto = d.idproducto
  WHERE d.cantidad > (
      SELECT AVG(d2.cantidad)
      FROM detalle_venta_3fn d2
      WHERE d2.idproducto = d.idproducto
  )
  ORDER BY v.idventa, p.nombre_producto;
  ```
- **Expresión en Cálculo Relacional de Tuplas (TRC):**
  `{ (v.idventa, v.fecha, c.nombre_cliente, p.nombre_producto, d.cantidad) | venta_3fn(v) ∧ cliente_3fn(c) ∧ detalle_venta_3fn(d) ∧ producto_3fn(p) ∧ c.idcliente = v.idcliente ∧ d.idventa = v.idventa ∧ p.idproducto = d.idproducto ∧ d.cantidad > prom_cant(d.idproducto) }`
- **Evidencia y resultado:**

![Consulta 01 - Valeria Alonso](01-valeriaalonso.png)

---

### Consulta 02 *(Subconsulta correlacionada con `NOT EXISTS`)*

- **Pregunta:** ¿Qué clientes registrados no han comprado ningún producto de color `'Azul'`?
- **Justificación de correlación:** Para cada cliente externo `c`, la subconsulta dentro de `NOT EXISTS` verifica si existe alguna venta suya (`v.idcliente = c.idcliente`) asociada a un producto de color `'Azul'`.
- **Consulta SQL:**
  ```sql
  SELECT c.idcliente,
         c.nombre_cliente,
         c.correo_cliente
  FROM cliente_3fn c
  WHERE NOT EXISTS (
      SELECT 1
      FROM venta_3fn v
      INNER JOIN detalle_venta_3fn d ON d.idventa = v.idventa
      INNER JOIN producto_3fn p ON p.idproducto = d.idproducto
      WHERE v.idcliente = c.idcliente
        AND p.color_producto = 'Azul'
  )
  ORDER BY c.idcliente;
  ```
  - **Expresión en Cálculo Relacional de Tuplas (TRC):**
  `{ (c.idcliente, c.nombre_cliente, c.correo_cliente) | cliente_3fn(c) ∧ ¬∃v ∃d ∃p (venta_3fn(v) ∧ detalle_venta_3fn(d) ∧ producto_3fn(p) ∧ v.idcliente = c.idcliente ∧ d.idventa = v.idventa ∧ p.idproducto = d.idproducto ∧ p.color_producto = 'Azul') }`
- **Evidencia y resultado:**

![Consulta 02 - Valeria Alonso](02-valeriaalonso.png)

---

### Consulta 03 *(Agrupación por color de producto)*

- **Pregunta:** ¿Cuántos renglones de venta, unidades totales e ingreso acumulado genera cada color de producto registrado en el catálogo?
- **Consulta SQL:**
  ```sql
  SELECT p.color_producto,
         COUNT(d.id_renglon) AS total_renglones,
         COALESCE(SUM(d.cantidad), 0) AS unidades_vendidas,
         COALESCE(SUM(d.cantidad * d.precio_unitario), 0.00)::numeric(12,2) AS ingreso_total
  FROM producto_3fn p
  LEFT JOIN detalle_venta_3fn d ON d.idproducto = p.idproducto
  GROUP BY p.color_producto
  ORDER BY ingreso_total DESC, p.color_producto;
  ```
  - **Expresión en Álgebra Relacional:**
  `γ color_producto, COUNT(id_renglon) → total_renglones, SUM(cantidad) → unidades_vendidas, SUM(cantidad * precio_unitario) → ingreso_total (producto_3fn ⟕ idproducto detalle_venta_3fn)`
- **Evidencia y resultado:**

![Consulta 03 - Valeria Alonso](03-valeriaalonso.png)

---

## 2. Explicación de un disparador (*trigger*) del equipo

El disparador de validación en el detalle de venta (`trg_validar_detalle_venta`, asociado a `fn_validar_detalle_venta()`) actúa como un filtro preventivo antes de que cualquier cambio quede guardado en la base de datos (`BEFORE INSERT OR UPDATE`). Cada vez que se intenta registrar un nuevo renglón o modificar la cantidad o el precio, la función revisa que la cantidad sea estrictamente mayor que cero y que el precio no sea negativo; si alguna de estas reglas falla, cancela la operación lanzando una excepción (`RAISE EXCEPTION`), evitando así inconsistencias o montos inválidos en las ventas.

---