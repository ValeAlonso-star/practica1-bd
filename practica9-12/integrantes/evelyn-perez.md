# Trabajo Individual — Consultas SQL, Álgebra/Cálculo Relacional y Disparadores

**Integrante:** Evelyn Yamilet Pérez Mateos  
**Base de datos:** `boutique_style` (PostgreSQL 18)  

---

## 1. Consultas propias

### Consulta 01 *(Subconsulta correlacionada)*

- **Pregunta:** ¿Qué clientes han realizado al menos una venta cuyo subtotal en algún renglón (`cantidad * precio_unitario`) sea mayor o igual a `$600.00`?
- **Justificación de correlación:** La subconsulta interior dentro de `EXISTS` depende directamente del valor `c.idcliente` de cada fila evaluada en la consulta exterior (`cliente_3fn c`).
- **Consulta SQL:**
  ```sql
  SELECT c.idcliente,
         c.nombre_cliente,
         c.correo_cliente
  FROM cliente_3fn c
  WHERE EXISTS (
      SELECT 1
      FROM venta_3fn v
      INNER JOIN detalle_venta_3fn d
          ON d.idventa = v.idventa
      WHERE v.idcliente = c.idcliente
        AND (d.cantidad * d.precio_unitario) >= 600.00
  )
  ORDER BY c.nombre_cliente;
  ```
**Expresión en Álgebra Relacional:** 

π idcliente, nombre, correo (σ ∃v∈venta,d∈detalle (v.idcliente=c.idcliente∧d.idventa=v.idventa∧d.cantidad⋅d.precio≥600)(c←cliente))
---

### Consulta 02 *(Subconsulta correlacionada)*

- **Pregunta:** ¿Qué productos aparecen en ventas con un `precio_unitario` superior al precio unitario promedio registrado para productos del mismo `color_producto`?
- **Justificación de correlación:** Para cada fila externa de `producto_3fn p`, la subconsulta calcula el promedio (`AVG`) filtrando por `p2.color_producto = p.color_producto`.
- **Consulta SQL:**
  ```sql
  SELECT DISTINCT p.idproducto,
                  p.nombre_producto,
                  p.color_producto,
                  d.precio_unitario
  FROM producto_3fn p
  INNER JOIN detalle_venta_3fn d
      ON d.idproducto = p.idproducto
  WHERE d.precio_unitario > (
      SELECT AVG(d2.precio_unitario)
      FROM detalle_venta_3fn d2
      INNER JOIN producto_3fn p2
          ON p2.idproducto = d2.idproducto
      WHERE p2.color_producto = p.color_producto
  )
  ORDER BY p.color_producto, d.precio_unitario DESC;
  ```
- **Expresión en Cálculo Relacional de Tuplas:**
{t∣∃p∈producto,∃d∈detalle(p.idproducto=d.idproducto∧t.idproducto=p.idproducto∧t.nombre=p.nombre∧t.color=p.color∧t.precio=d.precio∧d.precio>avgColor(p.color))}


---

### Consulta 03

- **Pregunta:** ¿Cuál es la cantidad total de artículos comprados y el importe total acumulado por cada cliente (incluyendo clientes sin ventas registradas)?
- **Consulta SQL:**
  ```sql
  SELECT c.idcliente,
         c.nombre_cliente,
         COALESCE(SUM(d.cantidad), 0) AS total_unidades,
         COALESCE(SUM(d.cantidad * d.precio_unitario), 0.00) AS total_gastado
  FROM cliente_3fn c
  LEFT JOIN venta_3fn v
      ON v.idcliente = c.idcliente
  LEFT JOIN detalle_venta_3fn d
      ON d.idventa = v.idventa
  GROUP BY c.idcliente, c.nombre_cliente
  ORDER BY total_gastado DESC, c.nombre_cliente;
  ```
- **Expresión en Álgebra Relacional:**

$$\gamma_{\text{idcliente, nombre\_cliente};\, \text{SUM}(\text{cantidad}) \rightarrow \text{total\_unidades},\, \text{SUM}(\text{cantidad} \cdot \text{precio\_unitario}) \rightarrow \text{total\_gastado}}\big(\text{cliente\_3fn} \mathbin{\Leftarrow\hspace{-0.35em}\bowtie} \text{venta\_3fn} \mathbin{\Leftarrow\hspace{-0.35em}\bowtie} \text{detalle\_venta\_3fn}\big)$$

---

## 2. Explicación de un disparador (*trigger*) del equipo

El disparador de auditoría en el detalle de venta funciona como un registro automático cada vez que se inserta, actualiza o borra una fila en la tabla (`FOR EACH ROW`). Sin que haya que llamarlo aparte, la función asociada toma los datos anteriores (`OLD`) o nuevos (`NEW`) del renglón modificado junto con la fecha y hora exacta en la que pasó, y guarda esa bitácora en `auditoria_detalle_venta`, lo que ayuda a llevar un control de cambios y cuidar la integridad de las ventas.

---
