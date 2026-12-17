# 7. Exposición, demostración gráfica, scripts y backups

## Accesos rápidos para la presentación

### 1. Grafana — Los 5 Dashboards (`Sevilla`)

> En `PC211` usa los enlaces de `localhost`; desde cualquier otro equipo de la red del aula usa `172.26.19.58`.

| Panel / Vista | Acceso local (`PC211`) | Acceso desde red (`172.26.19.58`) |
| :--- | :--- | :--- |
| **Grafana Inicio** | http://localhost:3000 | http://172.26.19.58:3000 |
| **00 - General (4 máquinas + servicios)** | http://localhost:3000/d/devops-general | http://172.26.19.58:3000/d/devops-general |
| **01 - Sevilla (Prometheus y Grafana)** | http://localhost:3000/d/devops-sevilla | http://172.26.19.58:3000/d/devops-sevilla |
| **02 - Hanoil (Apache2)** | http://localhost:3000/d/devops-hanoil | http://172.26.19.58:3000/d/devops-hanoil |
| **03 - Londres (MariaDB)** | http://localhost:3000/d/devops-londres | http://172.26.19.58:3000/d/devops-londres |
| **04 - Roma (Firewall OPNsense)** | http://localhost:3000/d/devops-roma | http://172.26.19.58:3000/d/devops-roma |

### 2. Grafana Alerting y Prometheus (`7/7` targets)

| Herramienta / Sección | Enlace directo (`PC211`) | Enlace desde red |
| :--- | :--- | :--- |
| **Reglas de alerta (5 activas)** | http://localhost:3000/alerting/list | http://172.26.19.58:3000/alerting/list |
| **Contact Points (Telegram + Discord)** | http://localhost:3000/alerting/notifications | http://172.26.19.58:3000/alerting/notifications |
| **Notification Policies (doble envío)** | http://localhost:3000/alerting/routes | http://172.26.19.58:3000/alerting/routes |
| **Prometheus — Targets (`7/7 UP`)** | http://localhost:9090/targets | http://172.26.19.58:9090/targets |
| **Prometheus — Consultas PromQL** | http://localhost:9090/query | http://172.26.19.58:9090/query |

### 3. Servicios y Exporters de los 4 servidores

| Nodo | Servicio / Endpoint | Enlace directo |
| :--- | :--- | :--- |
| **Sevilla** (`172.26.19.58`) | Node Exporter (`:9100`) | http://localhost:9100/metrics |
| **Hanoil** (`172.26.2.61`) | Web Apache2 (`:80`) | http://172.26.2.61/ |
| **Hanoil** (`172.26.2.61`) | Node Exporter (`:9100`) | http://172.26.2.61:9100/metrics |
| **Hanoil** (`172.26.2.61`) | Apache Exporter (`:9117`) | http://172.26.2.61:9117/metrics |
| **Londres** (`172.26.2.111`) | Node Exporter (`:9100`) | http://172.26.2.111:9100/metrics |
| **Londres** (`172.26.2.111`) | MySQLd Exporter (`:9104`) | http://172.26.2.111:9104/metrics |
| **Roma** (`172.26.2.211`) | WebGUI OPNsense (`:443`) | https://172.26.2.211 |
| **Roma** (`172.26.2.211`) | Node Exporter (`:9100`) | http://172.26.2.211:9100/metrics |

### 4. Documentación, configuraciones y repositorio GitHub

- **Repositorio GitHub:** https://github.com/Kiko-flp/Monitorizacion-de-Servicio
- **Portada e índice principal:** [README.md](../README.md)
- **Mapa de configuraciones:** [config/README.md](../config/README.md)
- **Apartados de la memoria:**
  - [1. Introducción y esquema de infraestructura](01_introduccion_infraestructura.md)
  - [2. Monitorización de Sevilla](02_monitorizacion_sevilla.md)
  - [3. Monitorización de Hanoil](03_monitorizacion_hanoil.md)
  - [4. Monitorización de Londres](04_monitorizacion_londres.md)
  - [5. Monitorización de Roma](05_monitorizacion_roma.md)
  - [6. Configuración de alertas](06_configuracion_alertas.md)
- **Scripts:** [`scripts/setup.sh`](../scripts/setup.sh) y [`scripts/verificar.sh`](../scripts/verificar.sh)

## Guion rápido de demostración gráfica (presentación)

1. **Verificación inicial en consola:** ejecutar `./scripts/verificar.sh` para comprobar en un solo comando que **Sevilla** (`7/7` targets y Grafana), **Hanoil**, **Londres** y **Roma** responden en verde.
2. **Prometheus (`http://localhost:9090/targets`):** enseñar los **7 targets activos en `UP`** (`prometheus`, `sevilla-node`, `hanoil-node`, `hanoil-apache`, `londres-node`, `londres-mariadb`, `roma-node`) con intervalo de *scrape* de `10s`.
3. **Grafana (`http://localhost:3000`):**
   - Abrir [`00 - General`](http://localhost:3000/d/devops-general) para mostrar los 6 indicadores `UP`, las barras comparativas de CPU, RAM y disco `/` de los 4 nodos y el tráfico de red.
   - Recorrer [`01 - Sevilla`](http://localhost:3000/d/devops-sevilla), [`02 - Hanoil`](http://localhost:3000/d/devops-hanoil) (peticiones HTTP/s y donut de workers de Apache), [`03 - Londres`](http://localhost:3000/d/devops-londres) (consultas/s y conexiones activas de MariaDB) y [`04 - Roma`](http://localhost:3000/d/devops-roma) (tráfico `vtnet0`/`vtnet1` y donut de memoria FreeBSD).
4. **Demostración de alertas:** abrir [Contact Points](http://localhost:3000/alerting/notifications) y [Reglas](http://localhost:3000/alerting/list) y lanzar una prueba en directo (o detener brevemente Apache en Hanoil) para mostrar el aviso simultáneo en **Telegram** y **Discord**.

## Automatización disponible (`scripts/`)

| Script | Función | Uso |
| :--- | :--- | :--- |
| [`scripts/setup.sh`](../scripts/setup.sh) | Despliegue desatendido para Hanoil o Londres en Debian 13 | `sudo ./scripts/setup.sh --role hanoil` / `sudo EXPORTER_DB_PASS="<CONTRASENA>" ./scripts/setup.sh --role londres` |
| [`scripts/verificar.sh`](../scripts/verificar.sh) | Verificación automática de Sevilla (`:9100`, `:9090` `7/7` targets, `:3000`), Hanoil (`:80`, `:9100`, `:9117`), Londres (`:9100`, `:9104`) y Roma (`:9100`) | `./scripts/verificar.sh` |

## Estrategia de copias de seguridad y recuperación

- **Sevilla:** los dashboards JSON, `prometheus.yml`, `docker-compose.yml` y plantillas de alertas están versionados en Git; las series temporales y la BD de Grafana residen en los volúmenes Docker `prometheus_data` y `grafana_data`.
- **Hanoil:** respaldo de `/var/www/html`, `/etc/apache2` y `/etc/default/prometheus-*` (`tar -czf ...`).
- **Londres:** volcado lógico consistente de MariaDB (`mariadb-dump --all-databases --single-transaction --routines --triggers > mariadb_YYYY-MM-DD.sql`) y respaldo de `/etc/default/prometheus-mysqld-exporter`.
- **Roma:** copia de seguridad del archivo `/conf/config.xml` de OPNsense (incluye interfaz, reglas `pf` y configuración `<NodeExporter>`).
- **Restauración:** levantar el contenedor LXC / VM OPNsense / Docker Compose, ejecutar `scripts/setup.sh` o `docker compose up -d`, restaurar los ficheros/volcados y validar con `./scripts/verificar.sh`.
