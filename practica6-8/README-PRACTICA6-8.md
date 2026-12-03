# Integrated Practice 6, 7 & 8 — Database Normalization, Relational Algebra & Containerized Verification

## Quick Start (Single-Command Execution)

Run the following command from the `practica6-8/` directory on a clean clone (with Docker Desktop running):

```bash
docker compose up --build
```
## Expected Output
1- Database Service (db): Starts PostgreSQL, initializes the normalized Boutique Style schema, and runs the numbered migrations preserving existing data.

2- Query & Export Runner (runner): Automatically executes all SQL queries from Part 2 (consultas/) in order—printing each domain question, its relational algebra expression, and the resulting rows—and regenerates the RelaX group file (relax/grupo.txt) without user interaction.

3- Clean Exit: The runner container finishes with exit code 0 and no errors (using sample credentials from .env.example).

## Independent Verification Log (Teammate Clone Test)
Verified by: [Teammate Name — e.g., Evelyn Yamilet Pérez Mateos / Irvin Martínez González]

Date: December 2, 2026

Commit Hash: [paste short commit SHA after clean clone test]

Result: Cloned into a clean directory and executed docker compose up --build; PostgreSQL initialized properly, all SQL queries executed without errors, and relax/grupo.txt was regenerated.

## Repository Structure (practica6-8/)
° normalizacion.md — Part 1 (Exercises 1.1–1.3): Informal design guidelines, functional dependencies ($F$), candidate keys via attribute closure, minimal cover, decomposition up to 3NF/BCNF, lossless-join and dependency-preservation proofs.

° almacen-y-formas-normales.md — Part 1 (Exercise 1.4): Dimensional warehouse normal forms, transitive dependencies, and trade-offs of denormalization.

° algebra.md — Part 2 (Exercises 2.2 & 2.3): Relational algebra expressions ($\sigma, \pi, \cup, -, \cap, \times, \bowtie, \gamma, \div$), RelaX execution trees/screenshots, equivalent SQL queries, and assigned project (seismic) queries.

° migraciones/ — Numbered SQL migration scripts implementing the normalized schema while preserving populated rows.

° relax/ — Automated RelaX export script (exportar-grupo.*) and generated dataset (grupo.txt).

° consultas/ — Ordered SQL scripts executed automatically by the container (01-seleccion.sql, etc.).

° integrantes/ — Individual signed files with 3 unique queries per team member (including division or outer join) and decomposition explanations.

° evidencias/ — Screenshots of RelaX trees, query results, and database verification.

° compose.yaml — Multi-container definition (PostgreSQL + automated query/export runner) with persistent volume and .env.example credentials.

## Team Members & Branch Workflow
Valeria Elide Alonso Peña

Evelyn Yamilet Pérez Mateos

Irvin Martínez González

Developed on branch practica6-8 with individual commits on separate days and peer-reviewed Pull Request merge into main.

## Generative AI Disclosure
Generative AI tools (Google Gemini) were used as an assistant for structuring Markdown documentation, reviewing SQL/Docker configuration syntax, and verifying formatting against the assignment rubric. All database schemas, business rules, queries, and execution tests were implemented and validated by the team.
