# 7. Monitorización, alertas y logs

## Métricas y servicios vigilados

### Nodos actualmente expuestos y recolectados en Sevilla

| Nodo | Endpoint | Métricas clave |
| :--- | :--- | :--- |
| **Sevilla** (`localhost` / `172.26.19.58`) | `http://localhost:9100/metrics` y `:9090/metrics` | `node_cpu_seconds_total`, `node_memory_MemAvailable_bytes`, `node_filesystem_avail_bytes`, `node_network_receive_bytes_total`, `up` |
| **Hanoil** (`172.26.2.61`) | `http://172.26.2.61:9100/metrics` | `node_cpu_seconds_total`, `node_memory_MemTotal_bytes`, `node_memory_MemAvailable_bytes`, `node_filesystem_size_bytes`, `node_filesystem_avail_bytes`, `node_network_receive_bytes_total`, `node_network_transmit_bytes_total` |
| **Hanoil** (`172.26.2.61`) | `http://172.26.2.61:9117/metrics` | `apache_up`, `apache_uptime_seconds_total`, `apache_accesses_total`, `apache_workers` |
| **Londres** (`172.26.2.111`) | `http://172.26.2.111:9100/metrics` | `node_cpu_seconds_total`, `node_memory_MemTotal_bytes`, `node_memory_MemAvailable_bytes`, `node_filesystem_size_bytes`, `node_filesystem_avail_bytes`, `node_network_receive_bytes_total`, `node_network_transmit_bytes_total` |
| **Londres** (`172.26.2.111`) | `http://172.26.2.111:9104/metrics` | `mysql_up`, `mysql_global_status_uptime`, `mysql_global_status_threads_connected`, `mysql_global_status_queries` |

### Consultas PromQL implementadas en los dashboards

- **Uso de CPU (%):**
  ```promql
  100 - (avg by (host) (rate(node_cpu_seconds_total{job=~".*-node",mode="idle"}[1m])) * 100)
  ```
- **Uso de memoria RAM (%):**
  ```promql
  (1 - (node_memory_MemAvailable_bytes{job=~".*-node"} / node_memory_MemTotal_bytes{job=~".*-node"})) * 100
  ```
- **Espacio usado en `/` (%):**
  ```promql
  (1 - (node_filesystem_avail_bytes{job=~".*-node",mountpoint="/",fstype!~"tmpfs|overlay|squashfs|ramfs|devtmpfs"} / node_filesystem_size_bytes{job=~".*-node",mountpoint="/",fstype!~"tmpfs|overlay|squashfs|ramfs|devtmpfs"})) * 100
  ```
- **Tráfico de red recibido (Bytes/s):**
  ```promql
  sum by (host) (rate(node_network_receive_bytes_total{job=~".*-node",device!~"lo|veth.*|docker.*|br-.*"}[1m]))
  ```
- **Disponibilidad de servicios:** `apache_up == 1` (Hanoil) y `mysql_up == 1` (Londres).

## Dashboards de Grafana aprovisionados

Todos los dashboards están versionados en `config/sevilla/grafana/dashboards/` y se cargan automáticamente en la carpeta **DevOps RC**:

| Dashboard | UID | Archivo |
| :--- | :--- | :--- |
| **00 - General \| DevOps RC, S.A.** *(pantalla principal)* | `devops-general` | [`00-general.json`](../config/sevilla/grafana/dashboards/00-general.json) |
| **01 - Sevilla \| Prometheus y Grafana** | `devops-sevilla` | [`01-sevilla.json`](../config/sevilla/grafana/dashboards/01-sevilla.json) |
| **02 - Hanoil \| Servidor Web Apache2** | `devops-hanoil` | [`02-hanoil.json`](../config/sevilla/grafana/dashboards/02-hanoil.json) |
| **03 - Londres \| Base de Datos MariaDB** | `devops-londres` | [`03-londres.json`](../config/sevilla/grafana/dashboards/03-londres.json) |
| **04 - Roma \| Firewall OPNsense / pfSense** *(preparado)* | `devops-roma` | [`04-roma.json`](../config/sevilla/grafana/dashboards/04-roma.json) |

## Alertas configuradas (Telegram y Discord)

En Grafana (`http://localhost:3000`) se han configurado los canales y reglas de alerta (plantillas sanitizadas en [`config/sevilla/grafana/alerting-examples/`](../config/sevilla/grafana/alerting-examples/), manteniendo las credenciales reales únicamente en la base de datos interna de Grafana):

- **Contact Points:**
  - `Telegram - DevOps RC` (`telegram`, bot `@Kikomolabot`)
  - `Discord - DevOps RC` (`discord`, webhook `Grafanna Devops RC`)
- **Notification Policy:** enrutamiento doble (`continue: true` hacia Telegram seguido de Discord) para cualquier alerta con etiqueta `severity`.
- **Reglas activas (`DevOps RC - Infraestructura`):**
  1. `Servidor Caído (Node Exporter)` (`up{job=~".*-node"} < 1`, `for: 30s`, `critical`)
  2. `Servicio Web Apache Caído (Hanoil)` (`apache_up{job="hanoil-apache"} < 1`, `for: 30s`, `critical`)
  3. `Servicio MariaDB Caído (Londres)` (`mysql_up{job="londres-mariadb"} < 1`, `for: 30s`, `critical`)
  4. `Uso Alto de CPU (> 80%)` (`for: 1m`, `warning`)
  5. `Uso Alto de Memoria RAM (> 85%)` (`for: 1m`, `warning`)

![Estado y prueba de alertas en Grafana](../img/sevilla_alertas_estado.png)

## Roma *(Pendiente)*

- **Roma (`172.26.2.211`):** pendiente de desplegar el firewall OPNsense/pfSense y descomentar su *job* en [`config/sevilla/prometheus.yml`](../config/sevilla/prometheus.yml).

## Ubicación de registros (`logs`)

| Servicio / Nodo | Ruta o comando de consulta |
| :--- | :--- |
| **Sevilla (Prometheus / Grafana / Node)** | `docker logs sevilla-prometheus`, `docker logs sevilla-grafana`, `docker logs sevilla-node-exporter` |
| **Apache2 (Hanoil)** | `/var/log/apache2/access.log` y `/var/log/apache2/error.log` |
| **MariaDB (Londres)** | `journalctl -u mariadb -n 50 --no-pager` / `/var/log/mysql/` |
| **Exporters (Hanoil y Londres)** | `journalctl -u prometheus-node-exporter -u prometheus-apache-exporter -u prometheus-mysqld-exporter` |
