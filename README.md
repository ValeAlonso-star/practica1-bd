# Prácticas 9 a 12 — Consultas Avanzadas, Disparadores, Seguridad e Integración Continua (`boutique_style`)

[![CI - Boutique Style](https://github.com/ValeAlonso-star/practica1-bd/actions/workflows/ci-boutique.yml/badge.svg)](https://github.com/ValeAlonso-star/practica1-bd/actions/workflows/ci-boutique.yml)

**Unidad de Aprendizaje:** Bases de Datos — ESCOM (IPN)  
**Base de datos:** `boutique_style` (PostgreSQL 16)  

**Integrantes:**
- Valeria Elide Alonso Peña
- Evelyn Yamilet Pérez Mateos
- Irvin Martínez González

---

## Estructura del Repositorio (`practica9-12`)

- `migraciones/` — Scripts SQL versionados para la reconstrucción de esquema, datos, índices, vistas, funciones, procedimientos, disparadores y roles (`00_tablas_y_datos.sql` a `05_vistas_y_permisos.sql`).
- `rebuild_boutique.sql` — Script maestro de reconstrucción no interactiva de la base de datos.
- `crear_y_editar_base.md` — Documentación de la reconstrucción desde cero (Ejercicio 2.1) y creación de vistas de reporte, seguridad y actualización (Ejercicio 2.2), con evidencias en `Evidencia parte 2/`.
- `consultas.md` — Consultas SQL de la Parte 3 y evidencias en `3.1_Consultas_SQL/` y `5.2_Consultas/`.
- `calculo.md` — Expresiones en Cálculo Relacional y evidencias en `Evidencias calculo.md/`.
- `procedimientos.md` — Procedimientos almacenados y evidencias en `4.3_Procedimientos/`.
- `01-disparadores.md` y `02-disparadores.md` — Implementación y pruebas de disparadores (*triggers*).
- `portabilidad.md` — Análisis de portabilidad del esquema y scripts.
- `integrantes/` — Trabajo individual firmado por cada integrante (`valeria-alonso.md`, `evelyn-perez.md`, etc.) con consultas propias, álgebra/cálculo relacional y explicación de disparadores.
- `compose.yaml` — Definición del entorno en contenedores Docker.

---

## Parte 5. El contenedor y la integración continua

### Ejecución no interactiva
La reconstrucción completa de `boutique_style` (tablas, datos, vistas, índices, disparadores y procedimientos) se ejecuta de forma automática y sin intervención del usuario mediante `rebuild_boutique.sql` y los scripts ordenados en `migraciones/`.

### Flujo de GitHub Actions (`ci-boutique.yml`)
El flujo `.github/workflows/ci-boutique.yml` se dispara automáticamente en cada **Pull Request** hacia `main` y ejecuta:
1. Un servicio de **PostgreSQL 16** con verificación de salud (`pg_isready`).
2. La reconstrucción del esquema y carga de datos de prueba desde los scripts versionados en `practica9-12/migraciones/` (`ON_ERROR_STOP=1`).
3. La verificación de consultas sobre las tablas y vistas reconstruidas (`cliente_3fn` y `vw_reporte_ventas`).

### Evidencia de Pull Requests
- **Pull Request con flujo fallido:** https://github.com/ValeAlonso-star/practica1-bd/pull/1
- **Pull Request con flujo exitoso:** https://github.com/ValeAlonso-star/practica1-bd/pull/2
