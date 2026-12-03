# Proyecto del Segundo Parcial de Bases de Datos — ESCOM (3CV2)

**Equipo:**
* Valeria Elide Alonso Peña
* Evelyn Yamilet Pérez Mateos
* Irvin Martínez González

---

## 1. Proyecto Propio: Boutique Style

Aplicación web desarrollada a partir del proyecto del primer parcial que permite registrar clientes y consultar la información almacenada en PostgreSQL mediante una API REST en Node.js/Express desplegada en Docker.

### Ejecución local de la aplicación
1. **Requisitos:** Docker Desktop encendido y PostgreSQL activo en el puerto `5433` con la base de datos `practica1`.
2. **Levantar backend en Docker:**
   ```powershell
   cd backend
   docker rm -f boutique-api 2>$null
   docker run -d --name boutique-api -p 3000:3000 --add-host=host.docker.internal:host-gateway -e DB_HOST=host.docker.internal -e DB_PORT=5433 -e DB_NAME=practica1 -e DB_USER=postgres -e DB_PASSWORD=practica1 boutique-backend

1-Comprobar conexión: Abrir http://localhost:3000/api/health en el navegador ({"ok":true,"message":"Conectado a PostgreSQL"}).
2-Probar registro web: Abrir index.html, capturar los datos de un cliente y enviar el formulario.   

## Esquema, Scripts y Evidencias del Registro
Diagrama Relacional Actualizado: diagrama-relacional.png   
Script DDL (Creación, claves y restricciones): esquema.sql   
Diccionario de Datos: diccionario-de-datos.pdf   
Transformación del Modelo: transformacion.pdf  
Migraciones y Scripts de la Práctica: Carpeta migraciones   
Evidencia 1 (Registro desde formulario web): 01-registro-web.png  
Evidencia 2 (Verificación SELECT en pgAdmin): 02-select-cliente-pgadmin.png

## Práctica Integrada (6, 7 y 8)
README de la Práctica Integrada 6-8: practica6-8/README-PRACTICA6-8.md  
Normalización (DF, claves candidatas, 3FN y FNBC): practica6-8/normalizacion.md 
Ejercicios de Álgebra Relacional y SQL: practica6-8/relax/algebra.md  
Grupo de RelaX (Dataset y consultas): Carpeta practica6-8/relax   

## 2. Proyecto Asignado: 
SismosRepositorio (Fork): (Pendiente de pegar la URL del fork del repositorio Seismic_Data_Geosciences) 
Versión Publicada (GitHub Pages): (Pendiente de pegar la URL de la versión estática publicada)   
Instrucciones de Montaje:Clonar el fork del repositorio en entorno local.Abrir index.html o levantar servidor local (ej. Live Server / npx serve) para ejecutar el entorno SQLite integrado en la aplicación.
Verificar la carga de tablas y registros sísmicos antes de ejecutar las consultas.   
Consultas, Árboles de Operadores, SQL y Resultados:
algebra-proyecto-asignado.md   
Carpeta consultas 2.2   
Carpeta evidencias 2.2  

## 3. Artículo y Exposición
Manuscrito del Proyecto Asignado (Sismos — R3):
PDF: https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf
Word (.docx): https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.docx
Reporte iThenticate: https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/ITHENTICATE_R3_05.pdf 
Referencia en APA 7 (con enlace y DOI si aplica): (Pendiente de pegar cita completa en APA 7 del artículo Seismic Data Geosciences)  
Presentación utilizada: (Pendiente de pegar enlace o ruta al archivo de presentación — PDF / Slides)

## Propuestas de mejora sobre el esquema:
Propuesta 1 (Extensión espacial PostGIS y geometría Point): ValeriaAlonsocambio-usuario.sql  
Propuesta 2 (Tabla de predicciones IA ia_predicciones_sismicas): ValeriaAlonsocambio-usuario.sql 

## Aportaciones por Integrante:
Valeria Elide Alonso Peña: Desarrollo del formulario web de registro, integración de API REST en Node.js/Express con PostgreSQL y Docker, evidencias de inserción, propuestas de mejora en SQL (PostGIS e IA) y documentación general. 

Evelyn Yamilet Pérez Mateos: Diseño del diagrama relacional actualizado, diccionario de datos, definición de restricciones DDL y desarrollo de consultas/ejercicios de la práctica integrada.   

Irvin Martínez González: Scripts de creación y carga SQL, pruebas de integridad referencial y apoyo en ejercicios de álgebra relacional y proyecto asignado.   







