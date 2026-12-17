# 7. Monitorización, alertas y logs

## Métricas y servicios vigilados

### Nodos actualmente expuestos (Hanoil y Londres)

| Nodo | Endpoint | Métricas clave |
| :--- | :--- | :--- |
| **Hanoil** (`172.26.2.61`) | `http://172.26.2.61:9100/metrics` | `node_cpu_seconds_total`, `node_memory_MemTotal_bytes`, `node_memory_MemAvailable_bytes`, `node_filesystem_size_bytes`, `node_filesystem_avail_bytes`, `node_network_receive_bytes_total`, `node_network_transmit_bytes_total` |
| **Hanoil** (`172.26.2.61`) | `http://172.26.2.61:9117/metrics` | `apache_up`, `apache_uptime_seconds_total`, `apache_accesses_total`, `apache_workers` |
| **Londres** (`172.26.2.111`) | `http://172.26.2.111:9100/metrics` | `node_cpu_seconds_total`, `node_memory_MemTotal_bytes`, `node_memory_MemAvailable_bytes`, `node_filesystem_size_bytes`, `node_filesystem_avail_bytes`, `node_network_receive_bytes_total`, `node_network_transmit_bytes_total` |
| **Londres** (`172.26.2.111`) | `http://172.26.2.111:9104/metrics` | `mysql_up`, `mysql_global_status_uptime`, `mysql_global_status_threads_connected`, `mysql_global_status_queries` |

### Consultas PromQL de referencia para Grafana

- **Uso de CPU (%):**
  ```promql
  100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
  ```
- **Uso de memoria RAM (%):**
  ```promql
  (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
  ```
- **Espacio usado en `/` (%):**
  ```promql
  (1 - (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"})) * 100
  ```
- **Tráfico de red recibido (bytes/s en `eth0`):**
  ```promql
  rate(node_network_receive_bytes_total{device="eth0"}[5m])
  ```
- **Disponibilidad de servicios:** `apache_up == 1` (Hanoil) y `mysql_up == 1` (Londres).

### Integración con Prometheus en Sevilla

El bloque `scrape_configs` listo para añadir al `prometheus.yml` de Sevilla se encuentra en [`config/sevilla/prometheus-targets-hanoil-londres.yml`](../config/sevilla/prometheus-targets-hanoil-londres.yml).

## Dashboards y Alertas *(Pendiente de integración en Sevilla y Roma)*

- **Dashboards de Grafana:** 4 dashboards individuales (**Sevilla**, **Hanoil**, **Londres**, **Roma**) + 1 dashboard general *(pendiente de adjuntar JSONs y capturas desde Sevilla)*.
- **Canales de alerta:** **Telegram** y **Discord** *(pendiente de documentar umbrales y evidencias de envío desde Alertmanager / Grafana)*.
- **Roma (`172.26.2.211`):** *(pendiente de añadir endpoints del firewall)*.

## Ubicación de registros (`logs`)

| Servicio / Nodo | Ruta o comando de consulta |
| :--- | :--- |
| **Apache2 (Hanoil)** | `/var/log/apache2/access.log` y `/var/log/apache2/error.log` |
| **MariaDB (Londres)** | `journalctl -u mariadb -n 50 --no-pager` / `/var/log/mysql/` |
| **Node / Apache / MySQLd Exporters** | `journalctl -u prometheus-node-exporter -u prometheus-apache-exporter -u prometheus-mysqld-exporter` |
