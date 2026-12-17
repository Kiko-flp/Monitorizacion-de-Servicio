# 5. Monitorización de Roma (Firewall OPNsense 26.7)

## Instalación y configuración (`172.26.2.211`)

El nodo **Roma** ejecuta **OPNsense 26.7.11p2 (`amd64` / FreeBSD 15)** sobre Proxmox con la interfaz LAN `vtnet0` configurada en `172.26.2.211/16`.

1. **Habilitación de administración y salida de red:**
   - Se activó el acceso SSH desde la interfaz web de OPNsense (*System → Settings → Administration → Secure Shell*) con autenticación mediante clave pública `Ed25519`.
   - Se configuró la ruta por defecto hacia el gateway de red (`172.26.0.1`) para acceder a los repositorios oficiales de OPNsense.
2. **Instalación de `os-node_exporter`:**
   ```sh
   pkg update
   pkg install -y os-node_exporter
   ```
3. **Activación nativa en `/conf/config.xml` y recarga con `configctl`:**
   - En OPNsense, el plugin `os-node_exporter` genera [`config/roma/node_exporter.rc.conf`](../config/roma/node_exporter.rc.conf) (`/etc/rc.conf.d/node_exporter`) a partir del bloque `<NodeExporter>` de `/conf/config.xml` ([`config/roma/opnsense-node_exporter-config.xml`](../config/roma/opnsense-node_exporter-config.xml)).
   - Resumen de red, regla `pf` y comandos en [`config/roma/network-summary.txt`](../config/roma/network-summary.txt).
   - Se habilitaron los colectores necesarios (`enabled`, `cpu`, `filesystem`, `loadavg`, `meminfo`, `netdev`, `time`) escuchando en `0.0.0.0:9100`, y se aplicaron los cambios:
     ```sh
     configctl template reload OPNsense/NodeExporter
     configctl node_exporter restart
     configctl node_exporter status
     ```

## Particularidades de métricas en FreeBSD

A diferencia de Linux, `node_exporter` en FreeBSD expone:
- **Memoria RAM:** `node_memory_size_bytes`, `node_memory_free_bytes`, `node_memory_inactive_bytes` y `node_memory_cache_bytes` (en lugar de `node_memory_MemTotal_bytes` / `node_memory_MemAvailable_bytes`).
- **Sistema de archivos raíz `/`:** `fstype="ufs"`.
- **Interfaces de red:** `vtnet0` (LAN) y `vtnet1` (WAN), excluyendo interfaces virtuales (`lo0`, `pflog0`, `enc0`, `pfsync0`).

## Integración en Prometheus y Grafana

- **Prometheus ([`config/sevilla/prometheus.yml`](../config/sevilla/prometheus.yml)):** job `roma-node` apuntando a `172.26.2.211:9100` (`host="Roma"`, `rol="firewall"`).
- **Grafana:** dashboard individual [`04-roma.json`](../config/sevilla/grafana/dashboards/04-roma.json) y panel `Roma Firewall` en [`00-general.json`](../config/sevilla/grafana/dashboards/00-general.json) adaptados con PromQL para FreeBSD.

## Verificación y capturas

- Servicio `node_exporter` corriendo y escuchando en `*:9100` (`sockstat -4 -l | grep 9100`).
- `http://172.26.2.211:9100/metrics` accesible desde `PC211` / Sevilla y target `roma-node` en estado `UP` en Prometheus.

![Estado de servicios y verificación en Roma](../img/roma_servicios_estado.png)

![Métricas de Node Exporter en Roma](../img/roma_node_exporter.png)

![Dashboard de Roma en Grafana](../img/grafana_dashboard_roma.png)
