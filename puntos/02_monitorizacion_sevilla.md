# 2. Monitorización de Sevilla (Prometheus y Grafana)

## Despliegue en Docker Compose

El servidor central **Sevilla** corre localmente en `PC211` (`172.26.19.58` / `localhost`) mediante [`config/sevilla/docker-compose.yml`](../config/sevilla/docker-compose.yml) en `network_mode: host`, levantando tres servicios con volúmenes persistentes (`prometheus_data` y `grafana_data`):

1. **`sevilla-node-exporter` (`prom/node-exporter:latest`, `:9100`):** expone métricas locales de CPU, memoria, disco y red montando `/` en solo lectura (`/:/host:ro,rslave`).
2. **`sevilla-prometheus` (`prom/prometheus:latest`, `:9090`):** lee [`config/sevilla/prometheus.yml`](../config/sevilla/prometheus.yml) y realiza *scraping* cada `10s` sobre los **7 targets activos** (`prometheus`, `sevilla-node`, `hanoil-node`, `hanoil-apache`, `londres-node`, `londres-mariadb`, `roma-node`).
3. **`sevilla-grafana` (`grafana/grafana:latest` v13.4.0, `:3000`):** carga automáticamente el *Data Source* [`prometheus.yml`](../config/sevilla/grafana/provisioning/datasources/prometheus.yml) y el proveedor de dashboards [`dashboards.yml`](../config/sevilla/grafana/provisioning/dashboards/dashboards.yml) en la carpeta **DevOps RC**.

```bash
cd config/sevilla
docker compose up -d
```

## Dashboards aprovisionados

| Dashboard | UID | Archivo |
| :--- | :--- | :--- |
| **00 - General \| DevOps RC, S.A.** *(inicio por defecto)* | `devops-general` | [`00-general.json`](../config/sevilla/grafana/dashboards/00-general.json) |
| **01 - Sevilla \| Prometheus y Grafana** | `devops-sevilla` | [`01-sevilla.json`](../config/sevilla/grafana/dashboards/01-sevilla.json) |
| **02 - Hanoil \| Servidor Web Apache2** | `devops-hanoil` | [`02-hanoil.json`](../config/sevilla/grafana/dashboards/02-hanoil.json) |
| **03 - Londres \| Base de Datos MariaDB** | `devops-londres` | [`03-londres.json`](../config/sevilla/grafana/dashboards/03-londres.json) |
| **04 - Roma \| Firewall OPNsense / pfSense** | `devops-roma` | [`04-roma.json`](../config/sevilla/grafana/dashboards/04-roma.json) |

## Consultas PromQL principales

- **Uso de CPU (%):** `100 - (avg by (host) (rate(node_cpu_seconds_total{job=~".*-node",mode="idle"}[1m])) * 100)`
- **Uso de RAM (%):** `((1 - (node_memory_MemAvailable_bytes{job=~".*-node"} / node_memory_MemTotal_bytes{job=~".*-node"})) * 100) or ((1 - ((node_memory_free_bytes{job=~".*-node"} + node_memory_inactive_bytes{job=~".*-node"} + node_memory_cache_bytes{job=~".*-node"}) / node_memory_size_bytes{job=~".*-node"})) * 100)`
- **Uso de disco `/` (%):** `(1 - (node_filesystem_avail_bytes{job=~".*-node",mountpoint="/",fstype!~"tmpfs|overlay|squashfs|ramfs|devtmpfs"} / node_filesystem_size_bytes{job=~".*-node",mountpoint="/",fstype!~"tmpfs|overlay|squashfs|ramfs|devtmpfs"})) * 100`
- **Tráfico de red RX (Bytes/s):** `sum by (host) (rate(node_network_receive_bytes_total{job=~".*-node",device!~"lo.*|veth.*|docker.*|br-.*|pflog.*|enc.*|pfsync.*"}[1m]))`

## Verificación y capturas

- Contenedores `sevilla-node-exporter`, `sevilla-prometheus` y `sevilla-grafana` activos (`Up`).
- `http://localhost:9090/-/healthy` responde saludable con **7/7 targets en `UP`**.
- `http://localhost:3000/api/health` responde `"database": "ok"`.
- **Logs:** `docker logs sevilla-prometheus`, `docker logs sevilla-grafana`, `docker logs sevilla-node-exporter`.

![Targets activos en Prometheus](../img/sevilla_prometheus_targets.png)

![Dashboard General en Grafana](../img/grafana_dashboard_general.png)

![Dashboard de Sevilla en Grafana](../img/grafana_dashboard_sevilla.png)
