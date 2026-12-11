# Punto 5.3. Ejecución de pruebas y detección de errores

El ejecutor [ejecutar-pruebas.sh](pruebas/ejecutar-pruebas.sh) llama los cuatro archivos SQL en orden (4.1, 4.2, 4.3, 4.4). `set -eu` detiene el shell si un comando falla; `ON_ERROR_STOP=1` detiene psql ante un error SQL no previsto; `-w` evita solicitar contraseña.

## Resultados reales (11/12/2026)

| Prueba | Resultado observado |
|---|---|
| 4.1 | Cero grupos descuadrados tras alta, cambio, baja y borrado en cascada. |
| 4.2 | Venta futura rechazada; auditoría solo con cambios; importe actualizado. |
| 4.3 | Venta válida aceptada; cantidad inválida rechazada; integridad conservada. |
| 4.4 | CALL autorizado; UPDATE directo rechazado. |
| Corrida completa | TODAS LAS PRUEBAS SUPERADAS; código de salida 0. |
| Error provocado en copia temporal | División por cero en 04-universidad.sql; código 3; no continuó la suite. |

Comando ejecutado en el entorno local (archivos previamente copiados al contenedor):

```powershell
docker exec seismic-data-visualization-system-db-1 sh /tmp/pruebas9-12/ejecutar-pruebas.sh
$LASTEXITCODE
```

![Pruebas completas](evidencias/05-ejecucion-correcta.webp)

![Fallo deliberado](evidencias/06-fallo-controlado.webp)

![Archivos y salida](evidencias/07-archivos-y-exit-code.webp)

**Requisitos:** las bases `universidad_avanzada` y `boutique_2_2` deben estar cargadas; la segunda con los disparadores, procedimientos y permisos del equipo. Se debe ejecutar como un rol de administración para crear el disparador de prueba y cambiar de rol. En el contenedor final debe suministrarse la autenticación mediante variables o configuración no interactiva. Las pruebas se ejecutan dentro de transacciones con ROLLBACK.

**Recuperación:** el ejecutor se transcribió de la captura y los SQL se reconstruyeron; no se ejecutaron de nuevo en el entorno actual. Cotejar con los archivos locales que produjeron las evidencias, especialmente 01-disparadores.sql, 02-procedimientos.sql y 04-universidad.sql. La prueba 4.1 instala temporalmente el disparador en la transacción y lo revierte; no reemplaza la migración definitiva del equipo.
