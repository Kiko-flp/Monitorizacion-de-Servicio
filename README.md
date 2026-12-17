# Monitorización de Servicio

Somos DevOps RC, S.A., una empresa dedicada a la monitorización de
sistemas informáticos, con sede en Coria del Río (Sevilla). En el servidor de
nuestra oficina tenemos instalados Prometheus y Grafana. Monitorizamos
sus parámetros básicos: CPU, memoria RAM, disco y red.

Actualmente también monitorizamos un servidor web situado en Hanói
(Vietnam). Nos han contratado en Londres (Reino Unido) para monitorizar
un servidor de bases de datos MariaDB y en Roma (Italia) para monitorizar
un firewall pfSense u OPNsense.

### Prerrequisitos

Antes de desplegar el entorno, las máquinas deben cumplir:

- **Sistema operativo:**
  - **Sevilla:** Ubuntu 26.04 LTS local (`PC211`) con Docker y Docker Compose v5.
  - **Hanoil y Londres:** Debian 13 (Trixie) en contenedores LXC de Proxmox con acceso `root` / `su`.
  - **Roma:** OPNsense o pfSense *(pendiente)*.
- **Red / Puertos:**
  - `22/TCP` (SSH): administración remota restringida mediante clave pública.
  - `80/TCP` (HTTP): servidor web Apache2 en **Hanoil** (`172.26.2.61`).
  - `3306/TCP` (MariaDB): solo escucha local (`127.0.0.1`) en **Londres** (`172.26.2.111`).
  - `9100/TCP` (`node_exporter`): métricas de sistema (CPU, disco, memoria y red) en Sevilla, Hanoil y Londres.
  - `9117/TCP` (`prometheus-apache-exporter`): métricas del servicio web Apache2 en **Hanoil**.
  - `9104/TCP` (`prometheus-mysqld-exporter`): métricas del servicio MariaDB en **Londres**.
  - `9090/TCP` (Prometheus) y `3000/TCP` (Grafana): servidor central **Sevilla** (`172.26.19.58` / `localhost`).
- **Paquetes / Contenedores requeridos:**
  - **Sevilla:** `docker`, `docker compose`, imágenes `prom/prometheus`, `prom/node-exporter` y `grafana/grafana`.
  - **Hanoil:** `apache2`, `prometheus-node-exporter`, `prometheus-apache-exporter`, `curl`.
  - **Londres:** `mariadb-server`, `prometheus-node-exporter`, `prometheus-mysqld-exporter`, `curl`.

### Esquema de infraestructura y servicios

**Leyenda:** 🟣 Central (Prometheus + Grafana) · 🔵 Servidores internos monitorizados · 🟠 Servicios aislados (solo local) · 🟢 Firewall perimetral

```text
DevOps RC, S.A. — Infraestructura de Monitorización
├── 🟣 Sevilla (PC211 / IP dinámica 172.26.19.58)         <- Servidor central [OPERATIVO - Docker Compose]
│   ├── Prometheus (9090/TCP)                             -> Scraping cada 10s de los 6 targets activos
│   ├── Grafana (3000/TCP)                                -> 1 dashboard general + 4 individuales aprovisionados
│   ├── node_exporter (9100/TCP)                          -> Métricas locales de CPU, RAM, disco y red
│   └── Alerting                                          -> 2 canales (Telegram + Discord) + 5 reglas [OPERATIVO]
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
└── 🟢 Roma (172.26.2.211)                                <- Firewall OPNsense / pfSense [PENDIENTE]
    └── Exporter / SNMP / Node Exporter                   -> Dashboard 04-roma preparado en Grafana
```

### Índice de contenido

1. [Introducción y definición del proyecto](puntos/01_introduccion.md)
2. [Arquitectura, topología y requisitos](puntos/02_arquitectura_requisitos.md)
3. [Instalación y configuración](puntos/03_instalacion_configuracion.md)
4. [Seguridad, pruebas y verificación](puntos/04_seguridad_verificacion.md)
5. [Automatización y scripts](puntos/05_automatizacion_scripts.md)
6. [Copias de seguridad y recuperación](puntos/06_backup_recuperacion.md)
7. [Monitorización, alertas y logs](puntos/07_monitorizacion_logs.md)

### Uso rápido

```bash
# 1. Clonar el repositorio
git clone https://github.com/Kiko-flp/Monitorizacion-de-Servicio.git
cd Monitorizacion-de-Servicio

# 2. Levantar Sevilla localmente con Docker Compose (Prometheus + Grafana + Node Exporter)
cd config/sevilla && docker compose up -d && cd ../..

# 3. Desplegar en un nodo Debian 13 (como root)
sudo ./scripts/setup.sh --role hanoil
# o para Londres (pasando la contraseña para el usuario exporter de MariaDB):
sudo EXPORTER_DB_PASS="<CONTRASENA_SEGURA>" ./scripts/setup.sh --role londres

# 4. Verificar Sevilla, Hanoil y Londres
./scripts/verificar.sh
```

### Capturas de funcionamiento y verificación

#### Sevilla (`172.26.19.58` / `localhost`) — Prometheus y Grafana
- **Targets activos en Prometheus (`http://localhost:9090/targets`):**
  ![Prometheus Targets](img/sevilla_prometheus_targets.png)
- **Dashboard General (4 nodos + servicios):**
  ![Dashboard General Grafana](img/grafana_dashboard_general.png)
- **Dashboard individual de Sevilla:**
  ![Dashboard Sevilla Grafana](img/grafana_dashboard_sevilla.png)
- **Dashboard individual de Hanoil (desde Grafana):**
  ![Dashboard Hanoil Grafana](img/grafana_dashboard_hanoil.png)
- **Dashboard individual de Londres (desde Grafana):**
  ![Dashboard Londres Grafana](img/grafana_dashboard_londres.png)

- **Alertas configuradas y probadas (Telegram y Discord):**
  ![Alerting Grafana Telegram y Discord](img/sevilla_alertas_estado.png)

#### Hanoil (`172.26.2.61`) — Servidor Web y Exporters
- **Estado de servicios, puertos y comprobación `curl`:**
  ![Estado de Hanoil](img/hanoil_servicios_estado.png)
- **Página web publicada en Apache2 (`http://172.26.2.61/`):**
  ![Web Hanoil](img/hanoil_web_apache.png)
- **Métricas del sistema (`:9100`) y de Apache (`:9117`):**
  ![Node Exporter Hanoil](img/hanoil_node_exporter.png)
  ![Apache Exporter Hanoil](img/hanoil_apache_exporter.png)

#### Londres (`172.26.2.111`) — MariaDB y Exporters
- **Estado de servicios, puertos y comprobación `curl`:**
  ![Estado de Londres](img/londres_servicios_estado.png)
- **Métricas del sistema (`:9100`) y de MariaDB (`:9104`):**
  ![Node Exporter Londres](img/londres_node_exporter.png)
  ![MySQLd Exporter Londres](img/londres_mysqld_exporter.png)

#### Pendientes de añadir
- *(Pendiente)* Despliegue y capturas de monitorización de **Roma** (`172.26.2.211` — Firewall OPNsense/pfSense).

### Licencia

Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

## Colaboradores del Proyecto:

Francisco López Pizarro

Oscar Lavado Vega

Daniel Silva Reina
