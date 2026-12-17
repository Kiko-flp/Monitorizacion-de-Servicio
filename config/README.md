# Configuraciones montadas por servidor (`config/`)

Este directorio reúne todas las configuraciones reales desplegadas en los cuatro nodos del proyecto (sanitizadas, sin contraseñas ni tokens).

## Sevilla (`PC211` / `172.26.19.58`) — Prometheus, Grafana y Node Exporter

| Archivo | Ruta en el servidor / contenedor | Función |
| :--- | :--- | :--- |
| [docker-compose.yml](sevilla/docker-compose.yml) | `/home/2asird/.../config/sevilla/docker-compose.yml` | Stack Docker Compose (`sevilla-node-exporter`, `sevilla-prometheus`, `sevilla-grafana`) |
| [prometheus.yml](sevilla/prometheus.yml) | `/etc/prometheus/prometheus.yml` | Scraping cada `10s` de los **7 targets** (Sevilla, Hanoil, Londres y Roma) |
| [datasources/prometheus.yml](sevilla/grafana/provisioning/datasources/prometheus.yml) | `/etc/grafana/provisioning/datasources/prometheus.yml` | Data Source por defecto `Prometheus` (`http://localhost:9090`) |
| [dashboards/dashboards.yml](sevilla/grafana/provisioning/dashboards/dashboards.yml) | `/etc/grafana/provisioning/dashboards/dashboards.yml` | Proveedor automático de dashboards (`DevOps RC`) |
| [00-general.json](sevilla/grafana/dashboards/00-general.json) | `/var/lib/grafana/dashboards/00-general.json` | Dashboard general (estado `UP`, comparativa en tiempo real e históricos) |
| [01-sevilla.json](sevilla/grafana/dashboards/01-sevilla.json) | `/var/lib/grafana/dashboards/01-sevilla.json` | Dashboard individual de **Sevilla** |
| [02-hanoil.json](sevilla/grafana/dashboards/02-hanoil.json) | `/var/lib/grafana/dashboards/02-hanoil.json` | Dashboard individual de **Hanoil** (Apache2) |
| [03-londres.json](sevilla/grafana/dashboards/03-londres.json) | `/var/lib/grafana/dashboards/03-londres.json` | Dashboard individual de **Londres** (MariaDB) |
| [04-roma.json](sevilla/grafana/dashboards/04-roma.json) | `/var/lib/grafana/dashboards/04-roma.json` | Dashboard individual de **Roma** (OPNsense / FreeBSD) |
| [alerting-examples/](sevilla/grafana/alerting-examples/) | Base de datos interna de Grafana | Plantillas sanitizadas de Contact Points (Telegram + Discord), Policy y 5 reglas |

## Hanoil (`172.26.2.61`) — Servidor Web Apache2

| Archivo | Ruta real en Hanoil | Función |
| :--- | :--- | :--- |
| [index.html](hanoil/index.html) | `/var/www/html/index.html` | Página HTML de presentación servida por Apache2 (`:80`) |
| [apache2/000-default.conf](hanoil/apache2/000-default.conf) | `/etc/apache2/sites-enabled/000-default.conf` | VirtualHost HTTP principal (`*:80`) |
| [apache2/status.conf](hanoil/apache2/status.conf) | `/etc/apache2/mods-enabled/status.conf` | Habilita `/server-status` con `Require local` y `ExtendedStatus On` |
| [prometheus-node-exporter.default](hanoil/prometheus-node-exporter.default) | `/etc/default/prometheus-node-exporter` | Opciones de arranque de `node_exporter` (`:9100`) |
| [prometheus-apache-exporter.default](hanoil/prometheus-apache-exporter.default) | `/etc/default/prometheus-apache-exporter` | Opciones de arranque de `apache_exporter` (`:9117`) |

## Londres (`172.26.2.111`) — Base de Datos MariaDB

| Archivo | Ruta real en Londres | Función |
| :--- | :--- | :--- |
| [mariadb/50-server.cnf](londres/mariadb/50-server.cnf) | `/etc/mysql/mariadb.conf.d/50-server.cnf` | Configuración del servidor MariaDB (`bind-address = 127.0.0.1`) |
| [mariadb/exporter-user.sql](londres/mariadb/exporter-user.sql) | Ejecutado en MariaDB | Creación de `'exporter'@'localhost'` (`PROCESS, REPLICATION CLIENT, SELECT`) |
| [my.cnf.example](londres/my.cnf.example) | `/var/lib/prometheus/.my.cnf` (`0600`) | Credenciales del exporter conectando por `/run/mysqld/mysqld.sock` |
| [prometheus-node-exporter.default](londres/prometheus-node-exporter.default) | `/etc/default/prometheus-node-exporter` | Opciones de arranque de `node_exporter` (`:9100`) |
| [prometheus-mysqld-exporter.default](londres/prometheus-mysqld-exporter.default) | `/etc/default/prometheus-mysqld-exporter` | Apunta `--config.my-cnf=/var/lib/prometheus/.my.cnf` (`:9104`) |

## Roma (`172.26.2.211`) — Firewall OPNsense 26.7.11p2

| Archivo | Ruta real en Roma | Función |
| :--- | :--- | :--- |
| [node_exporter.rc.conf](roma/node_exporter.rc.conf) | `/etc/rc.conf.d/node_exporter` | Servicio `node_exporter` generado por OPNsense escuchando en `0.0.0.0:9100` |
| [opnsense-node_exporter-config.xml](roma/opnsense-node_exporter-config.xml) | `/conf/config.xml` (`<NodeExporter>`) | Colectores habilitados (`cpu`, `filesystem`, `loadavg`, `meminfo`, `netdev`, `time`) |
| [network-summary.txt](roma/network-summary.txt) | Resumen de sistema / red | Interfaces (`vtnet0` / `vtnet1`), gateway, regla `pf` y comandos `configctl` |

*(Nota: la carpeta [`telegram/`](telegram/) forma parte de la plantilla base del repositorio).*
