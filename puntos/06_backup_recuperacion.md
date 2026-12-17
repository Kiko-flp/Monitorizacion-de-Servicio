# 6. Copias de seguridad y recuperación

## Estrategia de respaldo

Para garantizar la continuidad de los servicios monitorizados y de la propia plataforma de observabilidad, se definen respaldos periódicos de datos y configuración:

### 1. Londres (`172.26.2.111`) — Base de datos MariaDB
- **Qué se respalda:** bases de datos de MariaDB (volcado lógico consistente con `mariadb-dump`) y configuración en `/etc/mysql/` junto con `/etc/default/prometheus-mysqld-exporter`.
- **Comando recomendado de volcado:**
  ```bash
  mariadb-dump --all-databases --single-transaction --routines --triggers \
    > /var/backups/mariadb_$(date +%F).sql
  ```
- **Frecuencia sugerida:** copia diaria automatizada y retención de al menos 7 días, sincronizando los ficheros fuera del propio contenedor (repositorio de backups en Proxmox o almacenamiento externo).

### 2. Hanoil (`172.26.2.61`) — Servidor Web Apache2
- **Qué se respalda:** contenido web en `/var/www/html/`, virtualhosts y módulos en `/etc/apache2/`, y configuración de exporters en `/etc/default/prometheus-*`.
- **Respaldo rápido de configuración:**
  ```bash
  tar -czf /var/backups/hanoil_web_$(date +%F).tar.gz /var/www/html /etc/apache2 /etc/default/prometheus-*
  ```

### 3. Sevilla y Roma *(Pendiente)*
- **Sevilla:** exportación de los 5 dashboards de Grafana en JSON (versión controlada en este repositorio), `/etc/prometheus/prometheus.yml`, reglas de alertas y configuración de canales Telegram/Discord.
- **Roma:** copia del fichero `config.xml` de OPNsense/pfSense.

## Procedimiento de restauración

1. **Reconstrucción del nodo base:** levantar un nuevo contenedor LXC Debian 13 (o restaurar snapshot en Proxmox) y ejecutar `sudo ./scripts/setup.sh --role <hanoil|londres>`.
2. **Restauración de Hanoil:** extraer `/var/www/html` y `/etc/apache2` desde el archivo comprimido y reiniciar `apache2`.
3. **Restauración de Londres:** importar el volcado SQL en MariaDB (`mariadb < mariadb_YYYY-MM-DD.sql`), verificar la existencia del usuario `'exporter'@'localhost'` y comprobar el servicio con `./scripts/verificar.sh`.
