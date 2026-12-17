# 7. Exposición, automatización y copias de seguridad

## Automatización disponible (`scripts/`)

| Script | Función | Uso |
| :--- | :--- | :--- |
| [`scripts/setup.sh`](../scripts/setup.sh) | Despliegue desatendido para Hanoil o Londres en Debian 13 | `sudo ./scripts/setup.sh --role hanoil` / `sudo EXPORTER_DB_PASS="<CONTRASENA>" ./scripts/setup.sh --role londres` |
| [`scripts/verificar.sh`](../scripts/verificar.sh) | Verificación automática de Sevilla (`:9100`, `:9090` 6/6 targets, `:3000`), Hanoil (`:80`, `:9100`, `:9117`) y Londres (`:9100`, `:9104`) | `./scripts/verificar.sh` |

## Estrategia de copias de seguridad y recuperación

- **Sevilla:** los dashboards JSON, `prometheus.yml`, `docker-compose.yml` y plantillas de alertas están versionados en Git; las series temporales y la BD de Grafana residen en los volúmenes Docker `prometheus_data` y `grafana_data`.
- **Hanoil:** respaldo de `/var/www/html`, `/etc/apache2` y `/etc/default/prometheus-*` (`tar -czf ...`).
- **Londres:** volcado lógico consistente de MariaDB (`mariadb-dump --all-databases --single-transaction --routines --triggers > mariadb_YYYY-MM-DD.sql`) y respaldo de `/etc/default/prometheus-mysqld-exporter`.
- **Restauración:** levantar el contenedor LXC / Docker Compose, ejecutar `scripts/setup.sh` o `docker compose up -d`, restaurar los ficheros/volcados y validar con `./scripts/verificar.sh`.

## Guion de demostración gráfica (presentación)

1. **Verificación inicial en consola:** ejecutar `./scripts/verificar.sh` para mostrar que Sevilla, Hanoil y Londres responden en verde.
2. **Prometheus (`http://localhost:9090/targets`):** enseñar los 6 targets activos en `UP` y la frecuencia de *scrape* de `10s`.
3. **Grafana (`http://localhost:3000`):**
   - Mostrar el dashboard general (`00 - General | DevOps RC, S.A.`) con los estados `UP` y las gráficas comparativas de CPU, RAM, disco y red.
   - Recorrer los dashboards individuales de **Sevilla**, **Hanoil** (peticiones HTTP/s y workers de Apache) y **Londres** (consultas/s y conexiones activas de MariaDB).
4. **Demostración de alertas:** mostrar las 5 reglas configuradas en Grafana Alerting y una prueba en directo (o caída simulada de Apache en Hanoil) llegando simultáneamente a **Telegram** y **Discord**.
