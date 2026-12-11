# Cálculo relacional — Práctica 9 (Boutique Style)

## Ejercicio 1.1. Consultas en cálculo de tuplas

### 1. Clientes que han realizado al menos una compra (`EXISTS`)
- **Pregunta del dominio:** ¿Qué clientes registrados tienen al menos una venta asociada en la boutique?
- **Cálculo de tuplas (TRC):**
  $$\{ c.\text{nombre\_cliente},\, c.\text{correo\_cliente} \mid \text{cliente\_3fn}(c) \land \exists v\, (\text{venta\_3fn}(v) \land v.\text{idcliente} = c.\text{idcliente}) \}$$
- **Sintaxis para RelaX (pestaña TRC):**
  `{ c.nombre_cliente, c.correo_cliente | cliente_3fn(c) and exists v (venta_3fn(v) and v.idcliente = c.idcliente) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT c.nombre_cliente, c.correo_cliente
  FROM public.cliente_3fn c
  WHERE EXISTS (
    SELECT 1
    FROM public.venta_3fn v
    WHERE v.idcliente = c.idcliente
  );
  ```

### 2. Clientes sin ninguna compra registrada (`NOT EXISTS`)
- **Pregunta del dominio:** ¿Qué clientes están registrados pero aún no han realizado ninguna compra?
- **Cálculo de tuplas (TRC):**
  $$\{ c.\text{nombre\_cliente},\, c.\text{correo\_cliente} \mid \text{cliente\_3fn}(c) \land \neg \exists v\, (\text{venta\_3fn}(v) \land v.\text{idcliente} = c.\text{idcliente}) \}$$
- **Sintaxis para RelaX (pestaña TRC):**
  `{ c.nombre_cliente, c.correo_cliente | cliente_3fn(c) and not exists v (venta_3fn(v) and v.idcliente = c.idcliente) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT c.nombre_cliente, c.correo_cliente
  FROM public.cliente_3fn c
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.venta_3fn v
    WHERE v.idcliente = c.idcliente
  );

  ```

### 3. Productos que nunca se han vendido (`NOT EXISTS`)
- **Pregunta del dominio:** ¿Qué productos del catálogo no aparecen en ningún renglón de venta?
- **Cálculo de tuplas (TRC):**
  $$\{ p.\text{nombre\_producto},\, p.\text{color\_producto} \mid \text{producto\_3fn}(p) \land \neg \exists d\, (\text{detalle\_venta\_3fn}(d) \land d.\text{idproducto} = p.\text{idproducto}) \}$$
- **Sintaxis para RelaX (pestaña TRC):**
  `{ p.nombre_producto, p.color_producto | producto_3fn(p) and not exists d (detalle_venta_3fn(d) and d.idproducto = p.idproducto) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT p.nombre_producto, p.color_producto
  FROM public.producto_3fn p
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.detalle_venta_3fn d
    WHERE d.idproducto = p.idproducto
  );

  ```

### 4. Clientes que han comprado TODOS los productos de un color dado (`NOT EXISTS ... and not exists ...`)
- **Pregunta del dominio:** ¿Qué clientes han comprado todos los productos registrados del color `'Negro'`?
- **Cálculo de tuplas (TRC):**
  $$\{ c.\text{nombre\_cliente} \mid \text{cliente\_3fn}(c) \land \neg \exists p\, \Big(\text{producto\_3fn}(p) \land p.\text{color\_producto} = \text{'Negro'} \land \neg \exists d\, \big(\text{detalle\_venta\_3fn}(d) \land d.\text{idproducto} = p.\text{idproducto} \land \exists v\, (\text{venta\_3fn}(v) \land v.\text{idventa} = d.\text{idventa} \land v.\text{idcliente} = c.\text{idcliente})\big)\Big) \}$$
- **Sintaxis para RelaX (pestaña TRC):**
  `{ c.nombre_cliente | cliente_3fn(c) and not exists p (producto_3fn(p) and p.color_producto = 'Negro' and not exists d (detalle_venta_3fn(d) and d.idproducto = p.idproducto and exists v (venta_3fn(v) and v.idventa = d.idventa and v.idcliente = c.idcliente))) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT c.nombre_cliente
  FROM public.cliente_3fn c
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.producto_3fn p
    WHERE p.color_producto = 'Negro'
      AND NOT EXISTS (
        SELECT 1
        FROM public.detalle_venta_3fn d
        JOIN public.venta_3fn v ON v.idventa = d.idventa
        WHERE d.idproducto = p.idproducto
          AND v.idcliente = c.idcliente
      )
  );

  ```

### 5. Ventas con al menos un renglón de alta cantidad (`EXISTS`)
- **Pregunta del dominio:** ¿Qué ventas (`idventa` y `fecha`) incluyen al menos un producto comprado con `cantidad >= 2` y `precio_unitario > 0`?
- **Cálculo de tuplas (TRC):**
  $$\{ v.\text{idventa},\, v.\text{fecha} \mid \text{venta\_3fn}(v) \land \exists d\, (\text{detalle\_venta\_3fn}(d) \land d.\text{idventa} = v.\text{idventa} \land d.\text{cantidad} \ge 2 \land d.\text{precio\_unitario} > 0) \}$$
- **Sintaxis para RelaX (pestaña TRC):**
  `{ v.idventa, v.fecha | venta_3fn(v) and exists d (detalle_venta_3fn(d) and d.idventa = v.idventa and d.cantidad >= 2 and d.precio_unitario > 0) }`
- **SQL equivalente en PostgreSQL:**
  ```sql
  SELECT v.idventa, v.fecha
  FROM public.venta_3fn v
  WHERE EXISTS (
    SELECT 1
    FROM public.detalle_venta_3fn d
    WHERE d.idventa = v.idventa
      AND d.cantidad >= 2
      AND d.precio_unitario > 0
  );
  ```