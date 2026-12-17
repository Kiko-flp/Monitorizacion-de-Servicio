# 4. Monitorización de Londres (Base de Datos MariaDB)

## Instalación y configuración (`172.26.2.111`)

1. **Instalación de paquetes en Debian 13 (LXC Proxmox):**
   ```bash
   apt-get update
   apt-get install -y mariadb-server prometheus-node-exporter prometheus-mysqld-exporter curl
   systemctl enable --now mariadb prometheus-node-exporter
   ```
2. **Creación del usuario de monitorización y configuración de MariaDB:**
   - MariaDB escucha únicamente en loopback (`bind-address = 127.0.0.1`), según [`config/londres/mariadb/50-server.cnf`](../config/londres/mariadb/50-server.cnf).
   - Usuario de mínimos privilegios definido en [`config/londres/mariadb/exporter-user.sql`](../config/londres/mariadb/exporter-user.sql):
     ```sql
     CREATE USER IF NOT EXISTS 'exporter'@'localhost' IDENTIFIED BY '<CONTRASENA_SEGURA>';
     GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'localhost';
     FLUSH PRIVILEGES;
     ```
3. **Configuración de los exporters:**
   - `prometheus-node-exporter`: entorno en [`config/londres/prometheus-node-exporter.default`](../config/londres/prometheus-node-exporter.default).
   - `prometheus-mysqld-exporter`: se crea `/var/lib/prometheus/.my.cnf` tomando como base [`config/londres/my.cnf.example`](../config/londres/my.cnf.example) (socket `/run/mysqld/mysqld.sock`), con propietario `prometheus:prometheus` y permisos `0600`.
   - Se configura `/etc/default/prometheus-mysqld-exporter` con [`config/londres/prometheus-mysqld-exporter.default`](../config/londres/prometheus-mysqld-exporter.default):
     ```ini
     ARGS="--config.my-cnf=/var/lib/prometheus/.my.cnf"
     ```
   - Se habilita y reinicia el servicio:
     ```bash
     systemctl enable --now prometheus-mysqld-exporter
     systemctl restart prometheus-mysqld-exporter
     ```

*(Despliegue automatizado disponible en `sudo EXPORTER_DB_PASS="<CONTRASENA_SEGURA>" ./scripts/setup.sh --role londres`).*

## Seguridad y logs

- **MariaDB** escucha exclusivamente en `127.0.0.1:3306`, aislada de la red `172.26.0.0/16`.
- El usuario `'exporter'@'localhost'` únicamente dispone de `PROCESS`, `REPLICATION CLIENT` y `SELECT`, y sus credenciales se protegen con permisos `0600`.
- Acceso SSH mediante clave pública `Ed25519` (acceso directo `root` deshabilitado).
- **Logs:** `journalctl -u mariadb -u prometheus-node-exporter -u prometheus-mysqld-exporter` y `/var/log/mysql/`.

## Verificación y capturas

- `mariadb` (`127.0.0.1:3306`), `prometheus-node-exporter` (`*:9100`) y `prometheus-mysqld-exporter` (`*:9104`) activos.
- `http://172.26.2.111:9100/metrics` expone CPU, memoria, disco y red; `http://172.26.2.111:9104/metrics` reporta `mysql_up 1`.
- Métricas graficadas en el dashboard [`03-londres.json`](../config/sevilla/grafana/dashboards/03-londres.json) de Grafana (CPU, RAM, red `eth0`, consultas/s y conexiones activas).

![Estado de servicios y verificación en Londres](../img/londres_servicios_estado.png)

![Métricas de Node Exporter en Londres](../img/londres_node_exporter.png)

![Métricas de MySQLd Exporter en Londres](../img/londres_mysqld_exporter.png)

![Dashboard de Londres en Grafana](../img/grafana_dashboard_londres.png)
