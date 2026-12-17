# Monitorización de Servicio

Somos DevOps RC, S.A., una empresa dedicada a la monitorización de
sistemas informáticos, con sede en Coria del Río (Sevilla). En el servidor de
nuestra oficina tenemos instalados Prometheus y Grafana. Monitorizamos
sus parámetros básicos: CPU, memoria RAM, disco y red.

Actualmente también monitorizamos un servidor web situado en Hanói
(Vietnam). Nos han contratado en Londres (Reino Unido) para monitorizar
un servidor de bases de datos MariaDB y en Roma (Italia) para monitorizar
un firewall pfSense u OPNsense.

## Índice de contenido

| # | Apartado | Contenido | Estado |
| :-: | :--- | :--- | :--- |
| 1 | [Introducción y esquema de infraestructura](puntos/01_introduccion_infraestructura.md) | Objetivo, alcance, prerrequisitos, esquema de red y topología de IPs/puertos | Operativo |
| 2 | [Monitorización de Sevilla](puntos/02_monitorizacion_sevilla.md) | Docker Compose, Prometheus (`:9090`), Grafana (`:3000`), PromQL y 5 dashboards | Operativo |
| 3 | [Monitorización de Hanoil](puntos/03_monitorizacion_hanoil.md) | Apache2 (`:80`), `mod_status`, exporters (`:9100`, `:9117`), seguridad y capturas | Operativo |
| 4 | [Monitorización de Londres](puntos/04_monitorizacion_londres.md) | MariaDB (`127.0.0.1:3306`), exporters (`:9100`, `:9104`), seguridad y capturas | Operativo |
| 5 | [Monitorización de Roma](puntos/05_monitorizacion_roma.md) | Integración preparada del firewall OPNsense / pfSense (`172.26.2.211`) | Pendiente |
| 6 | [Configuración de alertas](puntos/06_configuracion_alertas.md) | Canales **Telegram** y **Discord**, política doble, 5 reglas y pruebas | Operativo |
| 7 | [Exposición, scripts y backups](puntos/07_exposicion_demostracion.md) | Automatización (`setup.sh` / `verificar.sh`), backups y guion de demo | Operativo |

## Índice de recursos técnicos

| Recurso | Descripción | Ruta |
| :--- | :--- | :--- |
| Stack de Sevilla | `docker-compose.yml`, `prometheus.yml` y provisioning de Grafana | [config/sevilla/](config/sevilla/) |
| Dashboards de Grafana | 1 general (`00-general.json`) + 4 individuales (`01` a `04`) | [config/sevilla/grafana/dashboards/](config/sevilla/grafana/dashboards/) |
| Plantillas de alertas | Contact points, política y 5 reglas sanitizadas | [config/sevilla/grafana/alerting-examples/](config/sevilla/grafana/alerting-examples/) |
| Configuración de Hanoil | Página web publicada en Apache2 (`index.html`) | [config/hanoil/](config/hanoil/) |
| Configuración de Londres | Plantillas `.my.cnf` y entorno de `prometheus-mysqld-exporter` | [config/londres/](config/londres/) |
| Script de despliegue | Instalación automatizada para Hanoil y Londres (`--role`) | [scripts/setup.sh](scripts/setup.sh) |
| Script de verificación | Comprobación integral de Sevilla, Hanoil y Londres | [scripts/verificar.sh](scripts/verificar.sh) |

## Licencia

Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

## Colaboradores del Proyecto

Francisco López Pizarro

Oscar Lavado Vega

Daniel Silva Reina
