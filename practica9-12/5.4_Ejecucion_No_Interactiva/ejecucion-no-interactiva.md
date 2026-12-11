# Punto 5.4. Terminar sin pedir nada al usuario

La ejecución local del script de 5.3 se hizo sin terminal interactiva y sin solicitar datos al usuario. El comando no usa `docker exec -it`, y todas las llamadas de psql incluyen `-X -w -v ON_ERROR_STOP=1`. Se establece `PGCONNECT_TIMEOUT=10`.

```powershell
docker exec seismic-data-visualization-system-db-1 sh /tmp/pruebas9-12/ejecutar-pruebas.sh
$LASTEXITCODE
```

**Resultado real:** «TODAS LAS PRUEBAS SUPERADAS», «Punto 5.3 completado», código 0. No fue necesario escribir contraseñas ni responder preguntas durante la corrida.

![Configuración del ejecutor](evidencias/01-ejecutor-no-interactivo.webp)

![Corrida no interactiva con código 0](evidencias/02-ejecucion-sin-preguntas.webp)

## Integración

El código del ejecutor se entrega en 5.3, `pruebas/ejecutar-pruebas.sh`. El comando único final del equipo debe invocarlo después de 5.1 y 5.2, sin solicitar entradas. Si se usa conexión TCP, proporcionar `PGHOST`, `PGUSER` y las credenciales mediante el entorno o un archivo seguro, sin subir contraseñas al repositorio. Debe propagarse cualquier código de salida distinto de cero.

**Alcance:** se verificó la suite local con las bases ya preparadas. No se verificó una instalación limpia del repositorio completo ni el comando integrado de 5.1–5.4.
