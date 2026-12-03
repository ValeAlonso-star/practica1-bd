# Practice 6–8: Normalization, Relational Algebra & Containerized Execution

This directory contains the database normalization scripts, relational algebra SQL queries, RelaX group export, and Docker Compose setup for **Boutique Style**.

## 1. Repository Structure

- `practica6-8/migraciones/`: SQL scripts that create the denormalized sample and migrate it into 3NF tables (`cliente_3fn`, `producto_3fn`, `venta_3fn`, `detalle_venta_3fn`).
- `practica6-8/Ejercicio_2.2/consultas/`: 13 relational algebra queries (`01-seleccion.sql` to `13-division.sql`).
- `practica6-8/relax/`: SQL export script (`exportar-grupo.sql`) and auto-generated RelaX group file (`grupo.txt`).
- `compose.yaml` & `.env.example`: Container orchestration and environment variable template at the repository root.
  
## 2. Docker Setup & Automated Execution

This stack runs PostgreSQL 16 with PostGIS (`db` / `pg-practica6-8`) and an automated query runner (`consultas` / `runner-practica6-8`) via Docker Compose. Data persists across restarts in the named volume `pgdata`.

### Run with a Single Command

From the repository root (`practica1-bd/`), run:

```bash
docker compose up --build
```
This command performs the full workflow automatically:

1- Initializes the practica1 database on first boot and runs 01-migracion-formas-normales.sql and 02-esquema-3fn.sql.

2- Waits until pg-practica6-8 reports a healthy status.

3- Executes all 13 SQL queries (01-seleccion.sql through 13-division.sql) with ON_ERROR_STOP=1.

4- Regenerates practica6-8/relax/grupo.txt directly from the database via practica6-8/relax/exportar-grupo.sql and exits with code 0.

### Reset Database from Scratch
To remove containers and the persistent pgdata volume before a clean initialization:

Bash
docker compose down -v --remove-orphans
docker compose up --build

## 3. Clean-Folder Verification Log

After cloning the repository into a new folder and running the single startup command above, record the verification details below:

| Valeria Alonso | `2026-12-03` | `e8a8a12` | Clean clone (`C:\Temp\prueba-limpia-bd`), `docker compose up --build` succeeded (exit code 0), and `relax/grupo.txt` regenerated. |

| Tester | Date (YYYY-MM-DD) | Commit Hash | Result / Notes |
| :--- | :--- | :--- | :--- |
| `<Teammate Name>` | `YYYY-MM-DD` | `<commit-hash>` | Clean clone, `docker compose up --build` succeeded (exit code 0), and `relax/grupo.txt` regenerated. |
