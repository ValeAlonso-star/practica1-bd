# Entrega por ejercicio — Prácticas 9, 10, 11 y 12

**Irvin Martinez Gonzalez**

Ocho carpetas: únicamente los ejercicios asignados 3.1–3.4, 4.3, 4.4, 5.3 y 5.4. Cada una contiene documentación, SQL o shell según corresponda, y capturas reales. Las cinco carpetas de 3.1–3.4 y 4.4 proceden de los ZIP anteriores; 4.3, 5.3 y 5.4 se recuperaron de la sesión de trabajo. Se adaptó la migración de 4.4 para permitir su ejecución después de 4.3.

| Punto | Archivos principales | Destino sugerido al integrar |
|---|---|---|
| 3.1 | consultas.md, consultas/*.sql | practica9-12/ |
| 3.2 | cuestionario-21-40.sql y .md | practica9-12/ |
| 3.3 | rendimiento.md y .sql | practica9-12/ |
| 3.4 | sismos_analiticas.md y consultas_sismos.sql | practica9-12/ |
| 4.3 | procedimientos.md, migraciones/04-procedimientos.sql | practica9-12/ |
| 4.4 | permisos_procedimientos.md, migraciones/044_permisos_procedimiento.sql | practica9-12/ |
| 5.3 | pruebas.md, pruebas/*.sql, pruebas/ejecutar-pruebas.sh | practica9-12/ |
| 5.4 | ejecucion-no-interactiva.md | practica9-12/ |

## Antes de fusionar

- Estas carpetas están separadas para facilitar la entrega. Al integrar en el repositorio, conservar o ajustar las rutas de imágenes enlazadas en cada Markdown; si se fusionan archivos, no sobrescribir evidencias ni trabajo de otros integrantes.
- Los archivos reconstruidos de 4.3 y 5.3 deben cotejarse con los originales de la computadora. No se pudieron recuperar los bytes exactos de los SQL de esos puntos. Las capturas no se fabricaron y muestran la ejecución previa, no una prueba nueva de las reconstrucciones.
- Conservar el orden de migraciones: tablas, vistas, índices, disparadores, procedimientos y permisos. El número 044 se puede renombrar para ajustarlo a la secuencia del equipo. No ejecutar dos copias de una misma prueba; la de 4.3 también aparece en 5.3 para la suite.
- La matriz de 4.4 es una actualización parcial; reconciliarla con los roles originales del equipo. Los resultados de 3.4 tienen las limitaciones de comparabilidad descritas en su Markdown. La carga Boutique debe corresponder a los datos con los que se tomaron las evidencias.
- 5.1, 5.2, GitHub Actions y el trabajo individual adicional no se incluyen porque no fueron solicitados en este ZIP. La comprobación integral en una máquina limpia depende del repositorio completo.
- Declarar en el README del equipo el apoyo de IA generativa para redactar, organizar y reconstruir scripts y documentación. Los resultados observados provienen de las capturas originales.
