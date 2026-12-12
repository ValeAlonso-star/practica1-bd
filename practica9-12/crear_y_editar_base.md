# Parte 2. Crear y editar la base — Prácticas 9 y 10 (Boutique Style)

## Ejercicio 2.1. La base desde cero
- **Script:** `rebuild_boutique.sql` (borra y recrea `boutique_style`, ejecuta las migraciones y carga datos en orden, y muestra el conteo de renglones por tabla).
- **Evidencia de la segunda ejecución (inicio y recreación):**

![Segunda corrida rebuild_boutique.sql - inicio](Evidencia%20parte%202/evidencia_2_1_parte1.png)

- **Evidencia de la segunda ejecución (cierre y conteo de renglones por tabla):**

![Segunda corrida rebuild_boutique.sql - conteo](Evidencia%20parte%202/evidencia_2_1_parte2.png)

## Ejercicio 2.2. Vistas
- **Script:** `migraciones/05_vistas_y_permisos.sql`

### 1. Vista de reporte (`vw_reporte_ventas`)
Oculta la reunión de cuatro tablas (`venta_3fn`, `cliente_3fn`, `detalle_venta_3fn` y `producto_3fn`) y calcula el importe por renglón (`cantidad * precio_unitario`).

![Evidencia Vista 1 - Reporte](Evidencia%20parte%202/evidencia_2_2_vista1_reporte.png)

### 2. Vista de seguridad (`vw_clientes_seguridad`)
Expone únicamente `idcliente`, `nombre_cliente` y `apellidos_cliente`, omitiendo columnas sensibles como `correo_cliente` y `telefono_cliente`. Se otorgó `SELECT` sobre la vista al rol `rol_consulta_p4` y se verificó que el rol puede consultar la vista pero recibe `permission denied` al intentar consultar directamente `public.cliente_3fn`.

![Evidencia Vista 2 - Seguridad](Evidencia%20parte%202/evidencia_2_2_vista2_seguridad.png)

### 3. Vista con prueba de `UPDATE` (`vw_productos_edicion`)
- **¿La acepta como actualizable?** Sí. PostgreSQL acepta el `UPDATE` sobre `vw_productos_edicion` (devolviendo `UPDATE 0` al no haber fila con `idproducto = 1` en esa prueba, o `UPDATE <n>` si coincide el filtro).
- **¿Por qué?** Es una vista simple definida sobre una sola tabla base (`producto_3fn`) sin `DISTINCT`, `GROUP BY`, funciones de ventana, `UNION`, `LIMIT` ni agregaciones, y proyecta columnas directas de la tabla, por lo que PostgreSQL la trata automáticamente como actualizable (`updatable`).

![Evidencia Vista 3 - UPDATE](Evidencia%20parte%202/evidencia_2_2_vista3_update.png)