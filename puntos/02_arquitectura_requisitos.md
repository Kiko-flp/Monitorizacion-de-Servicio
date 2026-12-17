# 2. Arquitectura, topología y requisitos

## Topología de red y sistemas

Todos los nodos operan dentro de la red `172.26.0.0/16` en el entorno virtualizado sobre **Proxmox**. Los servidores Hanoil y Londres corren en contenedores **LXC con Debian 13 (Trixie)**.

| Equipo / Nodo | Rol | IP / Dominio | Puertos | Estado |
| :--- | :--- | :--- | :--- | :--- |
| **Sevilla** | Servidor central (Prometheus + Grafana + Alertmanager) | Dinámica (DHCP) | `22/TCP`, `9090/TCP`, `3000/TCP`, `9100/TCP` | En progreso |
| **Hanoil** | Servidor Web (Apache2 + Node/Apache Exporters) | `172.26.2.61` | `22/TCP`, `80/TCP`, `9100/TCP`, `9117/TCP` | Operativo |
| **Londres** | Base de Datos (MariaDB + Node/MySQLd Exporters) | `172.26.2.111` | `22/TCP`, `3306/TCP` *(solo `127.0.0.1`)*, `9100/TCP`, `9104/TCP` | Operativo |
| **Roma** | Firewall perimetral (OPNsense / pfSense) | `172.26.2.211` | Gestión + exporter correspondiente | Pendiente |

## Flujo de monitorización

1. Cada nodo expone sus métricas en formato texto plano HTTP (`/metrics`) a través de sus exporters:
   - **Hanoil:** `:9100/metrics` (sistema) y `:9117/metrics` (Apache2).
   - **Londres:** `:9100/metrics` (sistema) y `:9104/metrics` (MariaDB).
2. **Sevilla** realiza peticiones HTTP periódicas (*pull / scraping*) contra las IPs y puertos anteriores utilizando la configuración de `config/sevilla/prometheus-targets-hanoil-londres.yml`.
3. **Grafana** consulta Prometheus como *Data Source* para alimentar los 4 dashboards individuales y el dashboard general.
4. Ante caídas de servicio (`up == 0`, `apache_up == 0`, `mysql_up == 0`) o saturación de recursos, se disparan alertas hacia **Telegram** y **Discord**.

## Requisitos de software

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
