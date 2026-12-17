# 4. Seguridad, pruebas y verificación

## Medidas de seguridad aplicadas

1. **Acceso SSH seguro:**
   - Acceso directo de `root` por SSH deshabilitado; administración con usuario estándar y elevación controlada.
   - Autenticación mediante clave pública `Ed25519` configurada en `~/.ssh/authorized_keys` (`0700` en `~/.ssh` y `0600` en `authorized_keys`).
2. **Aislamiento de servicios y mínimo privilegio:**
   - **MariaDB en Londres** escucha exclusivamente en `127.0.0.1:3306`, sin exposición directa en la red `172.26.0.0/16`.
   - El usuario `'exporter'@'localhost'` solo posee `PROCESS`, `REPLICATION CLIENT` y `SELECT` (sin capacidad de escritura ni administración).
   - Las credenciales del exporter en `/var/lib/prometheus/.my.cnf` pertenecen a `prometheus:prometheus` con permisos `0600`.
   - El endpoint `/server-status` de **Apache2 en Hanoil** mantiene `Require local` en `/etc/apache2/mods-enabled/status.conf`, de modo que solo es consultado localmente por `prometheus-apache-exporter`.
   - En **Sevilla**, los contenedores de Prometheus y Node Exporter montan únicamente en modo solo lectura (`:ro`) los ficheros de configuración y el sistema de archivos raíz (`/:/host:ro,rslave`), y Grafana tiene deshabilitado el registro público (`GF_USERS_ALLOW_SIGN_UP=false`).
3. **Protección de secretos en el repositorio:**
   - Ninguna contraseña real, archivo `.my.cnf`, `.env` o token se sube al repositorio (validado por `.gitignore` y `.github/workflows/ci.yml`).

## Comprobación del funcionamiento

Las pruebas se ejecutaron desde `PC211` (`172.26.19.58`) verificando conectividad de red, estado `active`/`Up` de todos los servicios y respuesta real de cada exporter, Prometheus y Grafana mediante [`scripts/verificar.sh`](../scripts/verificar.sh).

### Verificación en Sevilla (`172.26.19.58` / `localhost`)

- Contenedores `sevilla-node-exporter`, `sevilla-prometheus` y `sevilla-grafana` en estado `Up`.
- `http://localhost:9090/-/healthy` responde saludable y los **6 targets activos** (`prometheus`, `sevilla-node`, `hanoil-node`, `hanoil-apache`, `londres-node`, `londres-mariadb`) están en estado `UP`.
- `http://localhost:3000/api/health` responde `"database": "ok"` con los **5 dashboards** cargados y graficando métricas reales.
- **Alertas en Grafana:** configurados los *Contact Points* **Telegram - DevOps RC** y **Discord - DevOps RC** con doble envío en la *Notification Policy*, **5 reglas activas** (`health=ok`) y entrega verificada (`status=success`).

![Targets activos en Prometheus](../img/sevilla_prometheus_targets.png)

![Alerting Grafana Telegram y Discord](../img/sevilla_alertas_estado.png)

![Dashboard General en Grafana](../img/grafana_dashboard_general.png)

![Dashboard de Sevilla en Grafana](../img/grafana_dashboard_sevilla.png)

![Dashboard de Hanoil en Grafana](../img/grafana_dashboard_hanoil.png)

![Dashboard de Londres en Grafana](../img/grafana_dashboard_londres.png)

### Verificación en Hanoil (`172.26.2.61`)

- Servicios `apache2`, `prometheus-node-exporter` y `prometheus-apache-exporter` en estado `active`.
- Puertos TCP escuchando: `80` (Apache2), `9100` (Node Exporter) y `9117` (Apache Exporter).
- Petición HTTP a `http://172.26.2.61/` devuelve `HTTP 200` y `http://172.26.2.61:9117/metrics` devuelve `apache_up 1`.

![Estado de servicios y verificación en Hanoil](../img/hanoil_servicios_estado.png)

![Página web publicada en Hanoil](../img/hanoil_web_apache.png)

![Métricas de Node Exporter en Hanoil](../img/hanoil_node_exporter.png)

![Métricas de Apache Exporter en Hanoil](../img/hanoil_apache_exporter.png)

### Verificación en Londres (`172.26.2.111`)

- Servicios `mariadb`, `prometheus-node-exporter` y `prometheus-mysqld-exporter` en estado `active`.
- Puertos TCP escuchando: `127.0.0.1:3306` (MariaDB), `*:9100` (Node Exporter) y `*:9104` (MySQLd Exporter).
- `http://172.26.2.111:9100/metrics` expone métricas de CPU, memoria, disco y red; `http://172.26.2.111:9104/metrics` devuelve `mysql_up 1`.

![Estado de servicios y verificación en Londres](../img/londres_servicios_estado.png)

![Métricas de Node Exporter en Londres](../img/londres_node_exporter.png)

![Métricas de MySQLd Exporter en Londres](../img/londres_mysqld_exporter.png)
