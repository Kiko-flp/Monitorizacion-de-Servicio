# Monitorización de Servicio

Somos DevOps RC, S.A., una empresa dedicada a la monitorización de
sistemas informáticos, con sede en Coria del Río (Sevilla). En el servidor de
nuestra oficina tenemos instalados Prometheus y Grafana. Monitorizamos
sus parámetros básicos: CPU, memoria RAM, disco y red.

Actualmente también monitorizamos un servidor web situado en Hanói
(Vietnam). Nos han contratado en Londres (Reino Unido) para monitorizar
un servidor de bases de datos MariaDB y en Roma (Italia) para monitorizar
un firewall pfSense u OPNsense.

## Prerrequisitos

Antes de desplegar el entorno, las máquinas deben cumplir:

- **Sistemas operativos:**
  - **Sevilla (`PC211`, IP dinámica `172.26.19.58`):** Ubuntu 26.04 LTS con Docker y Docker Compose v5.
  - **Hanoil (`172.26.2.61`) y Londres (`172.26.2.111`):** Debian 13 (Trixie) en contenedores LXC de Proxmox.
  - **Roma (`172.26.2.211`):** OPNsense 26.7.11p2 (FreeBSD) en VM de Proxmox.
- **Red y puertos (`172.26.0.0/16`):**
  - `22/TCP` (SSH): administración remota.
  - `80/TCP` (HTTP): servidor web Apache2 en **Hanoil** (`172.26.2.61`).
  - `3306/TCP` (MariaDB): solo escucha local (`127.0.0.1`) en **Londres** (`172.26.2.111`).
  - `9100/TCP` (`node_exporter`): métricas de CPU, RAM, disco y red en todos los nodos.
  - `9117/TCP` (`prometheus-apache-exporter`): métricas de Apache2 en **Hanoil**.
  - `9104/TCP` (`prometheus-mysqld-exporter`): métricas de MariaDB en **Londres**.
  - `9090/TCP` (Prometheus) y `3000/TCP` (Grafana): servidor central **Sevilla**.
- **Paquetes / servicios requeridos:**
  - **Sevilla:** Docker + Docker Compose (`prom/prometheus`, `prom/node-exporter`, `grafana/grafana`).
  - **Hanoil:** `apache2`, `prometheus-node-exporter`, `prometheus-apache-exporter`, `curl`.
  - **Londres:** `mariadb-server`, `prometheus-node-exporter`, `prometheus-mysqld-exporter`, `curl`.
  - **Roma:** `os-node_exporter`.

## Esquema de red e infraestructura

**Leyenda:** 🟣 Central (Prometheus + Grafana) · 🔵 Servidores monitorizados · 🟠 Servicios aislados (solo local) · 🟢 Firewall perimetral

```text
DevOps RC, S.A. — Red 172.26.0.0/16
├── 🟣 Sevilla (PC211 / IP dinámica 172.26.19.58)         <- Servidor central [OPERATIVO]
│   ├── Prometheus (9090/TCP)                             -> Scraping cada 10s (7/7 targets activos)
│   ├── Grafana (3000/TCP)                                -> 1 dashboard general + 4 individuales
│   ├── node_exporter (9100/TCP)                          -> Métricas locales de CPU, RAM, disco y red
│   └── Alerting                                          -> Canales Telegram y Discord + 5 reglas [OPERATIVO]
│
├── 🔵 Hanoil (172.26.2.61)                               <- Servidor Web [OPERATIVO]
│   ├── Apache2 (80/TCP)                                  -> Publicación web + mod_status (/server-status local)
│   ├── prometheus-node-exporter (9100/TCP)               -> Métricas de CPU, RAM, disco y red
│   └── prometheus-apache-exporter (9117/TCP)             -> Métricas HTTP y estado de Apache (apache_up)
│
├── 🔵 Londres (172.26.2.111)                             <- Servidor de Bases de Datos [OPERATIVO]
│   ├── 🟠 MariaDB (127.0.0.1:3306)                       -> Base de datos aislada en loopback
│   ├── prometheus-node-exporter (9100/TCP)               -> Métricas de CPU, RAM, disco y red
│   └── prometheus-mysqld-exporter (9104/TCP)             -> Métricas de MariaDB (mysql_up, conexiones, queries)
│
└── 🟢 Roma (172.26.2.211)                                <- Firewall OPNsense 26.7 [OPERATIVO]
    ├── WebGUI (80/443 TCP) + SSH (22/TCP)                -> Gestión del firewall perimetral
    └── os-node_exporter (9100/TCP)                       -> Métricas de CPU, RAM, disco y red -> Dashboard 04-roma
```

## Índice de contenido

| # | Apartado | Contenido | Estado |
| :-: | :--- | :--- | :--- |
| 1 | [Introducción y esquema de infraestructura](puntos/01_introduccion_infraestructura.md) | Objetivo, alcance, prerrequisitos, esquema de red y topología de IPs/puertos | Operativo |
| 2 | [Monitorización de Sevilla](puntos/02_monitorizacion_sevilla.md) | Docker Compose, Prometheus (`:9090`), Grafana (`:3000`), PromQL y 5 dashboards | Operativo |
| 3 | [Monitorización de Hanoil](puntos/03_monitorizacion_hanoil.md) | Apache2 (`:80`), `mod_status`, exporters (`:9100`, `:9117`), seguridad y capturas | Operativo |
| 4 | [Monitorización de Londres](puntos/04_monitorizacion_londres.md) | MariaDB (`127.0.0.1:3306`), exporters (`:9100`, `:9104`), seguridad y capturas | Operativo |
| 5 | [Monitorización de Roma](puntos/05_monitorizacion_roma.md) | Firewall OPNsense 26.7 (`172.26.2.211`), `os-node_exporter` (`:9100`) y capturas | Operativo |
| 6 | [Configuración de alertas](puntos/06_configuracion_alertas.md) | Canales **Telegram** y **Discord**, política doble, 5 reglas y pruebas | Operativo |
| 7 | [Exposición, scripts y backups](puntos/07_exposicion_demostracion.md) | Automatización (`setup.sh` / `verificar.sh`), backups y guion de demo | Operativo |

## Índice de recursos técnicos

| Recurso | Descripción | Ruta |
| :--- | :--- | :--- |
| Mapa completo de `config/` | Relación de cada fichero montado con su ruta real en los 4 servidores | [config/README.md](config/README.md) |
| Stack de Sevilla | `docker-compose.yml`, `prometheus.yml` y provisioning de Grafana | [config/sevilla/](config/sevilla/) |
| Dashboards de Grafana | 1 general (`00-general.json`) + 4 individuales (`01` a `04`) | [config/sevilla/grafana/dashboards/](config/sevilla/grafana/dashboards/) |
| Plantillas de alertas | Contact points, política y 5 reglas sanitizadas | [config/sevilla/grafana/alerting-examples/](config/sevilla/grafana/alerting-examples/) |
| Configuración de Hanoil | Apache2 (`000-default.conf`, `status.conf`), `index.html` y defaults de exporters | [config/hanoil/](config/hanoil/) |
| Configuración de Londres | MariaDB (`50-server.cnf`, `exporter-user.sql`), `.my.cnf` y defaults de exporters | [config/londres/](config/londres/) |
| Configuración de Roma | OPNsense (`node_exporter.rc.conf`, `<NodeExporter>` XML y resumen de red) | [config/roma/](config/roma/) |
| Script de despliegue | Instalación automatizada para Hanoil y Londres (`--role`) | [scripts/setup.sh](scripts/setup.sh) |
| Script de verificación | Comprobación integral de Sevilla, Hanoil, Londres y Roma | [scripts/verificar.sh](scripts/verificar.sh) |

## Licencia

Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

## Colaboradores del Proyecto

- [Francisco López Pizano](https://github.com/Kiko-flp)
- [Óscar Lavado Vega](https://github.com/Mr-Folio)
- [Daniel Silva Reina](https://github.com/JohnDSil)
