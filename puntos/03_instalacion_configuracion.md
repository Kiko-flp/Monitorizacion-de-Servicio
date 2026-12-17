# 3. Instalación y configuración

## Sevilla (`172.26.19.58` / `PC211`) — Prometheus, Node Exporter y Grafana

Sevilla se ha desplegado localmente mediante **Docker Compose** con la configuración versionada en [`config/sevilla/`](../config/sevilla/):

1. **Archivo [`config/sevilla/docker-compose.yml`](../config/sevilla/docker-compose.yml):** levanta `sevilla-node-exporter` (`:9100`), `sevilla-prometheus` (`:9090`) y `sevilla-grafana` (`:3000`) en `network_mode: host` con volúmenes persistentes `prometheus_data` y `grafana_data`.
2. **Archivo [`config/sevilla/prometheus.yml`](../config/sevilla/prometheus.yml):** define el *scrape* cada `10s` para los 6 targets activos (`prometheus`, `sevilla-node`, `hanoil-node`, `hanoil-apache`, `londres-node`, `londres-mariadb`) y deja preparado el bloque comentado para `roma-node`.
3. **Provisioning automático en Grafana:**
   - *Data Source* por defecto `Prometheus` (`http://localhost:9090`) en [`config/sevilla/grafana/provisioning/datasources/prometheus.yml`](../config/sevilla/grafana/provisioning/datasources/prometheus.yml).
   - Proveedor de dashboards `DevOps RC` en [`config/sevilla/grafana/provisioning/dashboards/dashboards.yml`](../config/sevilla/grafana/provisioning/dashboards/dashboards.yml).
   - Los **5 dashboards JSON** en `config/sevilla/grafana/dashboards/`: `00-general.json`, `01-sevilla.json`, `02-hanoil.json`, `03-londres.json` y `04-roma.json`.
4. **Puesta en marcha:**
   ```bash
   cd config/sevilla
   docker compose up -d
   ```

---

## Hanoil (`172.26.2.61`) — Servidor Web y Exporters

### 1. Instalación de paquetes

```bash
apt-get update
apt-get install -y apache2 prometheus-node-exporter prometheus-apache-exporter curl
```

### 2. Configuración de Apache2 y `mod_status`

El paquete `prometheus-apache-exporter` consulta por defecto `http://localhost/server-status?auto`. Para que funcione, se habilita el módulo `status` (en Debian 13 viene habilitado con `Require local` en `/etc/apache2/mods-enabled/status.conf`):

```bash
a2enmod status
```

Se despliega la página de presentación del nodo en `/var/www/html/index.html` (copia exacta disponible en [`config/hanoil/index.html`](../config/hanoil/index.html)).

### 3. Habilitación de servicios

```bash
systemctl enable --now apache2 prometheus-node-exporter prometheus-apache-exporter
systemctl restart apache2 prometheus-apache-exporter
```

---

## Londres (`172.26.2.111`) — MariaDB y Exporters

### 1. Instalación de paquetes

```bash
apt-get update
apt-get install -y mariadb-server prometheus-node-exporter prometheus-mysqld-exporter curl
systemctl enable --now mariadb prometheus-node-exporter
```

### 2. Creación del usuario de monitorización en MariaDB

Se crea un usuario específico con privilegios mínimos (`PROCESS`, `REPLICATION CLIENT`, `SELECT`) accesible únicamente desde `localhost`:

```sql
CREATE USER IF NOT EXISTS 'exporter'@'localhost' IDENTIFIED BY '<CONTRASENA_SEGURA>';
GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'localhost';
FLUSH PRIVILEGES;
```

### 3. Configuración de `prometheus-mysqld-exporter`

En Debian 13, la unidad `prometheus-mysqld-exporter.service` se ejecuta con el usuario del sistema `prometheus` y lee las opciones desde `/etc/default/prometheus-mysqld-exporter`:

1. Crear `/var/lib/prometheus/.my.cnf` a partir de [`config/londres/my.cnf.example`](../config/londres/my.cnf.example) indicando el socket `/run/mysqld/mysqld.sock` y la contraseña real del usuario `exporter`.
2. Asegurar permisos restrictivos:
   ```bash
   chown prometheus:prometheus /var/lib/prometheus/.my.cnf
   chmod 0600 /var/lib/prometheus/.my.cnf
   ```
3. Configurar `/etc/default/prometheus-mysqld-exporter` con el contenido de [`config/londres/prometheus-mysqld-exporter.default`](../config/londres/prometheus-mysqld-exporter.default):
   ```ini
   ARGS="--config.my-cnf=/var/lib/prometheus/.my.cnf"
   ```
4. Habilitar y reiniciar el servicio:
   ```bash
   systemctl enable --now prometheus-mysqld-exporter
   systemctl restart prometheus-mysqld-exporter
   ```

---

## Roma (`172.26.2.211`) — Firewall OPNsense / pfSense *(Pendiente)*

*(Espacio reservado para documentar la configuración del firewall Roma y activar su target en `config/sevilla/prometheus.yml`).*

## Automatización

Consulta [`scripts/setup.sh`](../scripts/setup.sh) para reproducir de forma automática el despliegue de Hanoil o Londres.
