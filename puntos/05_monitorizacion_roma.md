# 5. Monitorización de Roma (Firewall OPNsense / pfSense)

> **Estado actual:** *Pendiente de despliegue del nodo Roma (`172.26.2.211`).*

## Integración preparada

1. **Firewall (`172.26.2.211`):** instalar y habilitar el exporter correspondiente (`os-node_exporter` en OPNsense o `prometheus_node_exporter` en pfSense) permitiendo peticiones desde la IP de Sevilla en el puerto `9100/TCP`.
2. **Prometheus en Sevilla ([`config/sevilla/prometheus.yml`](../config/sevilla/prometheus.yml)):** descomentar el bloque `roma-node` y recargar Prometheus (`curl -X POST http://localhost:9090/-/reload` o `docker compose restart prometheus`):
   ```yaml
   - job_name: "roma-node"
     static_configs:
       - targets: ["172.26.2.211:9100"]
         labels:
           host: "Roma"
           rol: "firewall"
   ```
3. **Grafana:** el dashboard [`04-roma.json`](../config/sevilla/grafana/dashboards/04-roma.json) y el panel `Roma Firewall` de [`00-general.json`](../config/sevilla/grafana/dashboards/00-general.json) ya están aprovisionados para mostrar estado, CPU, RAM, disco `/` y red en cuanto el target pase a `UP`.

## Capturas de verificación *(Pendiente)*

*(Añadir aquí las capturas del exporter/firewall de Roma y del dashboard `04-roma` en funcionamiento una vez desplegado).*
