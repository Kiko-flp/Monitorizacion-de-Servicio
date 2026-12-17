# 1. Introducción y definición del proyecto

## Objetivo

El proyecto **Monitorización de Servicio** plantea la infraestructura de observabilidad de **DevOps RC, S.A.** (con sede en Coria del Río, Sevilla) para centralizar la recogida de métricas de rendimiento, disponibilidad y estado de servicio de cuatro nodos distribuidos mediante **Prometheus** y **Grafana**, complementado con un sistema de alertas automáticas.

Concretamente, se busca:

- Supervisar en tiempo real los cuatro parámetros básicos de cada máquina: **CPU**, **memoria RAM**, **disco** y **red**.
- Monitorizar a nivel de aplicación los servicios críticos desplegados en cada sede (servidor web **Apache2** en Hanoil y base de datos **MariaDB** en Londres).
- Disponer de **4 dashboards individuales** (uno por servidor) y **1 dashboard general** en Grafana con una vista unificada del estado de toda la infraestructura.
- Notificar incidentes de forma inmediata a través de **dos canales de alerta: Telegram y Discord**.

## Alcance

La infraestructura del proyecto abarca los siguientes nodos (con identificador de grupo `xx = 11` para el direccionamiento IP estático en `172.26.2.0/16`):

| Nodo | Sede / Rol | Direccionamiento | Estado actual |
| :--- | :--- | :--- | :--- |
| **Sevilla** | Servidor central (Prometheus + Grafana + Node Exporter) | IP dinámica (`PC211`, `172.26.19.58`) | **Desplegado y verificado (Docker Compose + 5 dashboards)** |
| **Hanoil** | Servidor Web (Apache2) | `172.26.2.50 + 11` → `172.26.2.61` | **Desplegado y verificado** |
| **Londres** | Base de Datos (MariaDB) | `172.26.2.100 + 11` → `172.26.2.111` | **Desplegado y verificado** |
| **Roma** | Firewall (OPNsense / pfSense) | `172.26.2.200 + 11` → `172.26.2.211` | Pendiente de despliegue *(dashboard preparado)* |

### Estructura prevista de la memoria y presentación

1. Introducción y esquema de la infraestructura.
2. Captura de monitorización de **Sevilla**.
3. Captura de monitorización de **Hanoil**.
4. Captura de monitorización de **Londres**.
5. Captura de monitorización de **Roma**.
6. Configuración de alertas (**Telegram** + **Discord**).
7. Exposición y demostración gráfica (presentación).
