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

- **Sistema operativo:** Debian 13 (Trixie) en contenedores LXC de Proxmox para Sevilla, Hanoil y Londres; OPNsense o pfSense para Roma. Acceso `root` / `su` o `sudo`.
- **Red / Puertos:**
  - `22/TCP` (SSH): administración remota restringida mediante clave pública.
  - `80/TCP` (HTTP): servidor web Apache2 en **Hanoil** (`172.26.2.61`).
  - `3306/TCP` (MariaDB): solo escucha local (`127.0.0.1`) en **Londres** (`172.26.2.111`).
  - `9100/TCP` (`prometheus-node-exporter`): métricas de sistema (CPU, disco, memoria y red) en los nodos Debian.
  - `9117/TCP` (`prometheus-apache-exporter`): métricas del servicio web Apache2 en **Hanoil**.
  - `9104/TCP` (`prometheus-mysqld-exporter`): métricas del servicio MariaDB en **Londres**.
  - `9090/TCP` (Prometheus) y `3000/TCP` (Grafana): servidor central **Sevilla** *(en despliegue)*.
- **Paquetes requeridos:**
  - **Hanoil:** `apache2`, `prometheus-node-exporter`, `prometheus-apache-exporter`, `curl`.
  - **Londres:** `mariadb-server`, `prometheus-node-exporter`, `prometheus-mysqld-exporter`, `curl`.
  - **Sevilla:** `prometheus`, `grafana` *(pendiente de integración)*.

### Esquema de infraestructura y servicios

**Leyenda:** 🟣 Central (Prometheus + Grafana) · 🔵 Servidores internos monitorizados · 🟠 Servicios aislados (solo local) · 🟢 Firewall perimetral

```text
DevOps RC, S.A. — Infraestructura de Monitorización
├── 🟣 Sevilla (IP dinámica / DHCP)                       <- Servidor central de monitorización (en progreso)
│   ├── Prometheus (9090/TCP)                             -> Recolección de métricas (scraping) cada 15s
│   ├── Grafana (3000/TCP)                                -> 4 dashboards individuales + 1 dashboard general
│   └── Alerting                                          -> Notificaciones por Telegram y Discord
│
├── 🔵 Hanoil (172.26.2.61)                               <- Servidor Web [OPERATIVO]
│   ├── Apache2 (80/TCP)                                  -> Publicación web + mod_status (/server-status local)
│   ├── prometheus-node-exporter (9100/TCP)               -> Métricas de CPU, RAM, disco y red
│   └── prometheus-apache-exporter (9117/TCP)             -> Métricas HTTP y estado de Apache (apache_up)
│
├── 🔵 Londres (172.26.2.111)                             <- Servidor de Bases de Datos [OPERATIVO]
│   ├── 🟠 MariaDB (127.0.0.1:3306)                       -> Base de datos aislada en loopback
│   ├── prometheus-node-exporter (9100/TCP)               -> Métricas de CPU, RAM, disco y red
│   └── prometheus-mysqld-exporter (9104/TCP)             -> Métricas de MariaDB (mysql_up, conexiones, uptime)
│
└── 🟢 Roma (172.26.2.211)                                <- Firewall OPNsense / pfSense [PENDIENTE]
    └── Exporter / SNMP / Node Exporter                   -> Métricas de CPU, RAM, disco, red y estado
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

# 2. Desplegar en un nodo Debian 13 (como root)
sudo ./scripts/setup.sh --role hanoil
# o para Londres (pasando la contraseña para el usuario exporter de MariaDB):
sudo EXPORTER_DB_PASS="<CONTRASENA_SEGURA>" ./scripts/setup.sh --role londres

# 3. Verificar conectividad y métricas desde el equipo de administración o Sevilla
./scripts/verificar.sh
```

### Capturas de funcionamiento y verificación

#### Hanoil (`172.26.2.61`) — Servidor Web y Exporters
- **Estado de servicios, puertos y comprobación `curl`:**
  ![Estado de Hanoil](img/hanoil_servicios_estado.png)
- **Página web publicada en Apache2 (`http://172.26.2.61/`):**
  ![Web Hanoil](img/hanoil_web_apache.png)
- **Métricas del sistema (`http://172.26.2.61:9100/metrics`) y de Apache (`http://172.26.2.61:9117/metrics`):**
  ![Node Exporter Hanoil](img/hanoil_node_exporter.png)
  ![Apache Exporter Hanoil](img/hanoil_apache_exporter.png)

#### Londres (`172.26.2.111`) — MariaDB y Exporters
- **Estado de servicios, puertos y comprobación `curl`:**
  ![Estado de Londres](img/londres_servicios_estado.png)
- **Métricas del sistema (`http://172.26.2.111:9100/metrics`) y de MariaDB (`http://172.26.2.111:9104/metrics`):**
  ![Node Exporter Londres](img/londres_node_exporter.png)
  ![MySQLd Exporter Londres](img/londres_mysqld_exporter.png)

#### Pendientes de añadir por el equipo
- *(Pendiente)* Capturas de monitorización de **Sevilla** (Prometheus targets + Dashboards de Grafana).
- *(Pendiente)* Capturas de monitorización de **Roma** (Firewall OPNsense/pfSense).
- *(Pendiente)* Capturas de configuración y prueba de alertas (**Telegram** y **Discord**).

### Licencia

Este proyecto se distribuye bajo la licencia **GNU General Public License v3.0 (GPL-3.0)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.

## Colaboradores del Proyecto:

Francisco López Pizarro

Oscar Lavado Vega

Daniel Silva Reina
