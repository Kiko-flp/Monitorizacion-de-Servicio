# 6. Configuración de alertas (Telegram y Discord)

Las alertas están configuradas en **Grafana (`http://localhost:3000`)**. Para evitar exponer credenciales en GitHub, los secretos reales se almacenan únicamente en la base de datos interna de Grafana, mientras que en [`config/sevilla/grafana/alerting-examples/`](../config/sevilla/grafana/alerting-examples/) se versionan las plantillas sanitizadas.

## Canales configurados (*Contact Points*)

| Canal | Integración | Destino | Plantilla |
| :--- | :--- | :--- | :--- |
| **Telegram - DevOps RC** | `telegram` | Bot `@Kikomolabot` | [`contact-points.example.json`](../config/sevilla/grafana/alerting-examples/contact-points.example.json) |
| **Discord - DevOps RC** | `discord` | Webhook `Grafanna Devops RC` | [`contact-points.example.json`](../config/sevilla/grafana/alerting-examples/contact-points.example.json) |

## Política de notificación (*Notification Policy*)

En [`notification-policy.example.json`](../config/sevilla/grafana/alerting-examples/notification-policy.example.json) se define un enrutamiento doble para cualquier alerta con etiqueta `severity`:
1. Envío a `Telegram - DevOps RC` con `continue: true`.
2. Envío posterior a `Discord - DevOps RC` con `continue: false`.

## Reglas de alerta activas (`DevOps RC - Infraestructura`)

Definidas en [`alert-rules.example.json`](../config/sevilla/grafana/alerting-examples/alert-rules.example.json) y evaluando con estado `health=ok`:

| Regla | Condición | Duración (`for`) | Severidad |
| :--- | :--- | :--- | :--- |
| **Servidor Caído (Node Exporter)** | `up{job=~".*-node"} < 1` | `30s` | `critical` |
| **Servicio Web Apache Caído (Hanoil)** | `apache_up{job="hanoil-apache"} < 1` | `30s` | `critical` |
| **Servicio MariaDB Caído (Londres)** | `mysql_up{job="londres-mariadb"} < 1` | `30s` | `critical` |
| **Uso Alto de CPU (> 80%)** | CPU > `80%` | `1m` | `warning` |
| **Uso Alto de Memoria RAM (> 85%)** | RAM > `85%` | `1m` | `warning` |

## Pruebas de entrega y captura

- **Telegram - DevOps RC:** prueba desde la API de Grafana `v1beta1` → `HTTP 200` (`status=success`, `255ms`).
- **Discord - DevOps RC:** pruebas desde la API de Grafana `v1beta1` → `HTTP 200` (`status=success`, `605ms` y `284ms`).

![Estado y prueba de alertas en Grafana](../img/sevilla_alertas_estado.png)
