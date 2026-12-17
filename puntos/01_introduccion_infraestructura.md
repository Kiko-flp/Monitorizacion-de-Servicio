# 1. Introducción y esquema de la infraestructura

## Objetivo y alcance

El proyecto **Monitorización de Servicio** implementa la plataforma de observabilidad de **DevOps RC, S.A.** (con sede en Coria del Río, Sevilla) para supervisar mediante **Prometheus** y **Grafana** los cuatro parámetros básicos (**CPU**, **memoria RAM**, **disco** y **red**) junto con el estado de los servicios críticos de cuatro sedes dentro de la red `172.26.0.0/16` (identificador de grupo `xx = 11`):

- **Sevilla:** servidor central con Prometheus, Grafana (1 dashboard general + 4 individuales) y Node Exporter local.
- **Hanoil (`172.26.2.61`):** servidor web Apache2 (`node_exporter` + `apache_exporter`).
- **Londres (`172.26.2.111`):** servidor de bases de datos MariaDB (`node_exporter` + `mysqld_exporter`).
- **Roma (`172.26.2.211`):** firewall perimetral OPNsense 26.7.11p2 (`os-node_exporter` en `:9100`).
- **Alertas:** doble notificación en **Telegram** y **Discord** desde Grafana Alerting.

## Prerrequisitos

- **Sevilla (`PC211`, `172.26.19.58`):** Ubuntu 26.04.1 LTS con `docker` y `docker compose` v5.5.1.
- **Hanoil y Londres:** contenedores LXC **Debian 13 (Trixie)** sobre Proxmox con acceso `root` / `su`.
- **Roma:** OPNsense 26.7.11p2 (FreeBSD 15) sobre Proxmox (`os-node_exporter` `1.2` + `node_exporter` `1.11.0_10`).
- **Puertos utilizados:** `22/TCP` (SSH), `80/TCP` (Apache2 Hanoil), `3306/TCP` (MariaDB solo `127.0.0.1` Londres), `9100/TCP` (`node_exporter`), `9117/TCP` (`apache_exporter`), `9104/TCP` (`mysqld_exporter`), `9090/TCP` (Prometheus) y `3000/TCP` (Grafana).

## Esquema de infraestructura y servicios

**Leyenda:** 🟣 Central (Prometheus + Grafana) · 🔵 Servidores internos monitorizados · 🟠 Servicios aislados (solo local) · 🟢 Firewall perimetral

```text
DevOps RC, S.A. — Infraestructura de Monitorización
├── 🟣 Sevilla (PC211 / IP dinámica 172.26.19.58)         <- Servidor central [OPERATIVO - Docker Compose]
│   ├── Prometheus (9090/TCP)                             -> Scraping cada 10s de los 7 targets activos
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
└── 🟢 Roma (172.26.2.211)                                <- Firewall OPNsense 26.7 [OPERATIVO]
    └── os-node_exporter (9100/TCP)                       -> Métricas FreeBSD -> Dashboard 04-roma
```

## Topología y versiones de software

| Equipo / Nodo | Rol | IP | Puertos | Estado |
| :--- | :--- | :--- | :--- | :--- |
| **Sevilla** | Prometheus + Grafana + Node Exporter | Dinámica (`172.26.19.58`) | `3000/TCP`, `9090/TCP`, `9100/TCP` | Operativo |
| **Hanoil** | Servidor Web (Apache2) | `172.26.2.61` | `22/TCP`, `80/TCP`, `9100/TCP`, `9117/TCP` | Operativo |
| **Londres** | Base de Datos (MariaDB) | `172.26.2.111` | `22/TCP`, `3306/TCP` *(solo `127.0.0.1`)*, `9100/TCP`, `9104/TCP` | Operativo |
| **Roma** | Firewall (OPNsense 26.7) | `172.26.2.211` | `22/TCP`, `80/TCP`, `443/TCP`, `9100/TCP` | Operativo |

- **Sevilla (imágenes Docker):** `prom/prometheus:latest`, `prom/node-exporter:latest`, `grafana/grafana:latest` (`13.4.0`).
- **Hanoil (Debian 13):** `apache2` (`2.4.72-1~deb13u1`), `prometheus-node-exporter` (`1.9.0-1+b4`), `prometheus-apache-exporter` (`1.0.9-1+b7`), `curl` (`8.14.1-2+deb13u7`).
- **Londres (Debian 13):** `mariadb-server` (`1:11.8.9+ds-0+deb13u1`), `prometheus-node-exporter` (`1.9.0-1+b4`), `prometheus-mysqld-exporter` (`0.17.2-1+b4`), `curl` (`8.14.1-2+deb13u7`).
