# Ejercicio 4.3. Procedimientos almacenados — Boutique Style

Base `boutique_2_2`, PostgreSQL 17, Docker. Evidencias del 10/12/2026.

## Procedimientos

- `registrar_venta`: recibe datos de una venta y su detalle; comprueba que cantidad, precio, fecha y referencias sean válidos. Inserta en `venta_3fn` y `detalle_venta_3fn`. El disparador de importe actualiza el total. Si falla una sentencia, no se conserva una venta parcial.
- `actualizar_color_producto`: recibe el identificador y el nuevo color; rechaza un color vacío o un producto inexistente. Se ejecuta como su propietario mediante `SECURITY DEFINER`; los permisos se documentan en 4.4.

Código: [04-procedimientos.sql](migraciones/04-procedimientos.sql). Prueba: [02-procedimientos.sql](pruebas/02-procedimientos.sql).

## Resultados observados

| Estado | Ventas | Detalles |
|---|---:|---:|
| Antes | 12 | 12 |
| CALL válido | 13 | 13 |
| CALL rechazado | 13 | 13 |
| ROLLBACK final | 12 | 12 |

La llamada válida registró la venta; la llamada inválida produjo «La cantidad debe ser positiva». La prueba mostró «OK: integridad conservada». En el segundo procedimiento, la prueba del producto 10 cambió temporalmente Negro por Azul y se deshizo; véase 4.4.

En un segundo gestor como MySQL habría que reescribir PL/pgSQL, `RAISE EXCEPTION` (por `SIGNAL`), el manejo de errores y el control de privilegios. No se afirma que se haya ejecutado la versión portada.

![Creación de los procedimientos](evidencias/01-creacion-procedimientos.webp)

![Prueba real](evidencias/02-pruebas-procedimientos.webp)

**Nota de recuperación:** los SQL de este apartado se reconstruyeron a partir de capturas y del procedimiento conservado de 4.4. No son una copia byte a byte de los archivos locales; cotejar con los originales antes de sustituirlos. La prueba reconstruida requiere la migración de disparadores y `importe_total` del equipo. Las capturas son las ejecuciones originales.
