# 3. Monitorización de Hanoil (Servidor Web Apache2)

## Instalación y configuración (`172.26.2.61`)

1. **Instalación de paquetes en Debian 13 (LXC Proxmox):**
   ```bash
   apt-get update
   apt-get install -y apache2 prometheus-node-exporter prometheus-apache-exporter curl
   ```
2. **Habilitación de `mod_status` y página web:**
   - El exporter `prometheus-apache-exporter` consulta localmente `http://localhost/server-status?auto`, habilitado mediante `a2enmod status` con [`config/hanoil/apache2/status.conf`](../config/hanoil/apache2/status.conf) (`Require local`, `ExtendedStatus On`).
   - VirtualHost principal en [`config/hanoil/apache2/000-default.conf`](../config/hanoil/apache2/000-default.conf) y página de presentación [`config/hanoil/index.html`](../config/hanoil/index.html) en `/var/www/html/index.html`.
   - Entornos de los exporters en [`prometheus-node-exporter.default`](../config/hanoil/prometheus-node-exporter.default) y [`prometheus-apache-exporter.default`](../config/hanoil/prometheus-apache-exporter.default).
3. **Arranque de servicios:**
   ```bash
   systemctl enable --now apache2 prometheus-node-exporter prometheus-apache-exporter
   systemctl restart apache2 prometheus-apache-exporter
   ```

*(Despliegue automatizado disponible en `sudo ./scripts/setup.sh --role hanoil`, documentado en [`scripts/setup.sh`](../scripts/setup.sh)).*

## Seguridad y logs

- Acceso directo de `root` por SSH deshabilitado; autenticación mediante clave pública `Ed25519`.
- `/server-status` mantiene `Require local`, sin exposición directa hacia la red externa.
- **Logs:** `/var/log/apache2/access.log`, `/var/log/apache2/error.log` y `journalctl -u prometheus-node-exporter -u prometheus-apache-exporter`.

## Verificación y capturas

- `apache2`, `prometheus-node-exporter` (`:9100`) y `prometheus-apache-exporter` (`:9117`) activos.
- `http://172.26.2.61/` devuelve `HTTP 200` y `http://172.26.2.61:9117/metrics` reporta `apache_up 1`.
- Métricas visibles en el dashboard [`02-hanoil.json`](../config/sevilla/grafana/dashboards/02-hanoil.json) de Grafana (CPU, RAM, red `eth0`, peticiones/s y workers).

![Estado de servicios y verificación en Hanoil](../img/hanoil_servicios_estado.png)

![Página web publicada en Hanoil](../img/hanoil_web_apache.png)

![Métricas de Node Exporter en Hanoil](../img/hanoil_node_exporter.png)

![Métricas de Apache Exporter en Hanoil](../img/hanoil_apache_exporter.png)

![Dashboard de Hanoil en Grafana](../img/grafana_dashboard_hanoil.png)
