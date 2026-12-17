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
3. **Protección de secretos en el repositorio:**
   - Ninguna contraseña real, archivo `.my.cnf`, `.env` o token se sube al repositorio (validado por `.gitignore` y `.github/workflows/ci.yml`).

## Comprobación del funcionamiento

Las pruebas se ejecutaron desde el equipo de administración (`PC211`, `172.26.19.58`) verificando conectividad de red, estado `active` de todos los servicios y respuesta real de cada exporter. También pueden repetirse con [`scripts/verificar.sh`](../scripts/verificar.sh).

### Verificación en Hanoil (`172.26.2.61`)

- Servicios `apache2`, `prometheus-node-exporter` y `prometheus-apache-exporter` en estado `active`.
- Puertos TCP escuchando: `80` (Apache2), `9100` (Node Exporter) y `9117` (Apache Exporter).
- Petición HTTP a `http://172.26.2.61/` devuelve `HTTP 200`.
- `http://172.26.2.61:9117/metrics` devuelve `apache_up 1`.

![Estado de servicios y verificación en Hanoil](../img/hanoil_servicios_estado.png)

![Página web publicada en Hanoil](../img/hanoil_web_apache.png)

![Métricas de Node Exporter en Hanoil](../img/hanoil_node_exporter.png)

![Métricas de Apache Exporter en Hanoil](../img/hanoil_apache_exporter.png)

### Verificación en Londres (`172.26.2.111`)

- Servicios `mariadb`, `prometheus-node-exporter` y `prometheus-mysqld-exporter` en estado `active`.
- Puertos TCP escuchando: `127.0.0.1:3306` (MariaDB), `*:9100` (Node Exporter) y `*:9104` (MySQLd Exporter).
- `http://172.26.2.111:9100/metrics` expone métricas de CPU (`node_cpu_seconds_total`), memoria (`node_memory_MemTotal_bytes`), disco (`node_filesystem_size_bytes`) y red (`node_network_receive_bytes_total`).
- `http://172.26.2.111:9104/metrics` devuelve `mysql_up 1`.

![Estado de servicios y verificación en Londres](../img/londres_servicios_estado.png)

![Métricas de Node Exporter en Londres](../img/londres_node_exporter.png)

![Métricas de MySQLd Exporter en Londres](../img/londres_mysqld_exporter.png)
