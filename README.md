# Boutique Style — Prácticas 9 a 12 (Integración Continua con GitHub Actions)

[![CI - Boutique Style](https://github.com/ValeAlonso-star/practica1-bd/actions/workflows/ci-boutique.yml/badge.svg)](https://github.com/ValeAlonso-star/practica1-bd/actions/workflows/ci-boutique.yml)

Implementación de Integración Continua (CI) con **GitHub Actions** para el proyecto de base de datos **Boutique Style** en **PostgreSQL 16**. En cada Pull Request hacia las ramas configuradas se levanta una instancia limpia de PostgreSQL 16, se reconstruye el esquema y los datos desde los scripts versionados en `practica9-12/migraciones/` y se ejecutan consultas de verificación.

## Integrantes
- Valeria Elide Alonso Peña
- Evelyn Yamilet Pérez Mateos
- Irvin Martínez González

## Estructura del proyecto
- `.github/workflows/ci-boutique.yml`: definición del workflow de GitHub Actions que ejecuta el servicio de PostgreSQL 16, aplica los scripts de migración y valida consultas.
- `practica9-12/migraciones/`: scripts SQL versionados (`00_tablas_y_datos.sql`, `01_esquema_tablas.sql`, `02_indices_y_vistas.sql`, `03_funciones_y_procedimientos.sql`, `04_disparadores.sql`, `05_vistas_y_permisos.sql`) para reconstruir la base `boutique_style`.
- `practica9-12/README.md`: documentación de la práctica, insignia de estado de CI y evidencia de Pull Requests.

## Flujo de validación en Pull Requests
1. Se abre o actualiza un Pull Request hacia `practica9-12` (o ramas configuradas).
2. GitHub Actions inicia el servicio `postgres:16` con la base `boutique_style`.
3. Se ejecutan los scripts versionados de `practica9-12/migraciones/` con `ON_ERROR_STOP=1`.
4. Se corren consultas de verificación sobre las tablas y vistas reconstruidas; si algún script o consulta falla, el check marca error y bloquea o evidencia el fallo antes del merge.

## Evidencia de Pull Requests
- **Pull Request con flujo fallido:** https://github.com/ValeAlonso-star/practica1-bd/pull/15
- **Pull Request con flujo exitoso:** https://github.com/ValeAlonso-star/practica1-bd/pull/16