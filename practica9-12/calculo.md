# Cálculo relacional — Práctica 9 (Boutique Style)

## Ejercicio 1.1. Consultas en cálculo de tuplas

### 1. Clientes que han realizado al menos una compra (`EXISTS`)
- **Pregunta del dominio:** ¿Qué clientes registrados tienen al menos una venta asociada en la boutique?
- **Cálculo de tuplas (TRC):**
  $$\{ c.\text{nombre\_cliente},\, c.\text{correo\_cliente} \mid \text{cliente\_3fn}(c) \land \exists v\, (\text{venta\_3fn}(v) \land v.\text{idcliente} = c.\text{idcliente}) \}$$
- **Sintaxis para RelaX (pestaña TRC):**
  `{ c.nombre, c.correo | cliente(c) and exists v (venta(v) and v.idcliente = c.idcliente) }`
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
  `{ c.nombre, c.correo | cliente(c) and not exists v (venta(v) and v.idcliente = c.idcliente) }`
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
  