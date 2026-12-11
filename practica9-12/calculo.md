# Cálculo relacional — Práctica 9 (Boutique Style)

## Ejercicio 1.1. Consultas en cálculo de tuplas

### 1. Clientes que han realizado al menos una compra (`EXISTS`)
- **Pregunta del dominio:** ¿Qué clientes registrados tienen al menos una venta asociada en la boutique?
- **Cálculo de tuplas (TRC):**

$$\{ c.\text{nombre}, c.\text{correo} \mid \text{cliente}(c) \land \exists v\, (\text{venta}(v) \land v.\text{idcliente} = c.\text{idcliente}) \}$$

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

- **Evidencia en RelaX (TRC):**

![Consulta 1 TRC](Evidencias%20calculo.md/imgtrc_1_clientes_con_compra.png)