# 2. Arquitectura, topología y requisitos

## Topología de red y sistemas

Todos los nodos operan dentro de la red `172.26.0.0/16`. **Sevilla** corre localmente en `PC211` (Ubuntu 26.04 LTS) mediante **Docker Compose** en modo `network_mode: host`, mientras que **Hanoil** y **Londres** corren en contenedores **LXC Debian 13 (Trixie)** sobre **Proxmox**.

| Equipo / Nodo | Rol | IP / Dominio | Puertos | Estado |
| :--- | :--- | :--- | :--- | :--- |
| **Sevilla** | Servidor central (Prometheus + Grafana + Node Exporter) | Dinámica (`172.26.19.58` / `localhost`) | `3000/TCP`, `9090/TCP`, `9100/TCP` | Operativo |
| **Hanoil** | Servidor Web (Apache2 + Node/Apache Exporters) | `172.26.2.61` | `22/TCP`, `80/TCP`, `9100/TCP`, `9117/TCP` | Operativo |
| **Londres** | Base de Datos (MariaDB + Node/MySQLd Exporters) | `172.26.2.111` | `22/TCP`, `3306/TCP` *(solo `127.0.0.1`)*, `9100/TCP`, `9104/TCP` | Operativo |
| **Roma** | Firewall perimetral (OPNsense / pfSense) | `172.26.2.211` | Gestión + exporter correspondiente | Pendiente |

## Flujo de monitorización

1. Cada nodo expone sus métricas en formato texto plano HTTP (`/metrics`):
   - **Sevilla:** `localhost:9100/metrics` (sistema local) y `localhost:9090/metrics` (Prometheus).
   - **Hanoil:** `172.26.2.61:9100/metrics` (sistema) y `172.26.2.61:9117/metrics` (Apache2).
   - **Londres:** `172.26.2.111:9100/metrics` (sistema) y `172.26.2.111:9104/metrics` (MariaDB).
2. **Sevilla (Prometheus)** realiza *scraping* cada `10s` según [`config/sevilla/prometheus.yml`](../config/sevilla/prometheus.yml).
3. **Grafana** (v13.4.0 en `:3000`) consulta automáticamente el *Data Source* `Prometheus` aprovisionado y muestra **1 dashboard general + 4 dashboards individuales**.
4. Ante caídas de servicio (`up == 0`, `apache_up == 0`, `mysql_up == 0`) o saturación de recursos, se dispararán alertas hacia **Telegram** y **Discord** *(pendiente de configurar credenciales)*.

## Requisitos de software

### Sevilla (`172.26.19.58` / `PC211`) — Ubuntu 26.04.1 LTS + Docker Compose v5.5.1

| Servicio / Contenedor | Imagen | Función |
| :--- | :--- | :--- |
| `sevilla-node-exporter` | `prom/node-exporter:latest` | Métricas locales de CPU, RAM, disco y red (`9100/TCP`) |
| `sevilla-prometheus` | `prom/prometheus:latest` | Recolección y almacenamiento de series temporales (`9090/TCP`) |
| `sevilla-grafana` | `grafana/grafana:latest` (13.4.0) | Visualización con 5 dashboards aprovisionados (`3000/TCP`) |

### Hanoil (`172.26.2.61`) — Debian 13 (Trixie)

| Paquete | Versión instalada | Función |
| :--- | :--- | :--- |
| `apache2` | `2.4.72-1~deb13u1` | Servidor web HTTP (`80/TCP`) y `mod_status` |
| `prometheus-node-exporter` | `1.9.0-1+b4` | Métricas de CPU, RAM, disco y red (`9100/TCP`) |
| `prometheus-apache-exporter` | `1.0.9-1+b7` | Métricas de peticiones, workers y disponibilidad (`9117/TCP`) |
| `curl` | `8.14.1-2+deb13u7` | Comprobación HTTP y de endpoints de métricas |

### Londres (`172.26.2.111`) — Debian 13 (Trixie)

| Paquete | Versión instalada | Función |
| :--- | :--- | :--- |
| `mariadb-server` | `1:11.8.9+ds-0+deb13u1` | Motor de base de datos relacional (`127.0.0.1:3306`) |
| `prometheus-node-exporter` | `1.9.0-1+b4` | Métricas de CPU, RAM, disco y red (`9100/TCP`) |
| `prometheus-mysqld-exporter` | `0.17.2-1+b4` | Métricas de rendimiento y disponibilidad de MariaDB (`9104/TCP`) |
| `curl` | `8.14.1-2+deb13u7` | Comprobación local y remota de métricas |
