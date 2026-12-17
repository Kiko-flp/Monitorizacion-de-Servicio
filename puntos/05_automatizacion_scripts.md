# 5. Automatización y scripts

## Scripts incluidos

| Script | Función | Uso |
| :--- | :--- | :--- |
| `scripts/setup.sh` | Instala y configura paquetes, usuario exporter y servicios según el rol del nodo (`hanoil` o `londres`) | `sudo ./scripts/setup.sh --role hanoil` / `sudo EXPORTER_DB_PASS="<CONTRASENA>" ./scripts/setup.sh --role londres` |
| `scripts/verificar.sh` | Comprueba desde la red el servicio HTTP y los endpoints `/metrics` de Hanoil y Londres | `./scripts/verificar.sh` |

### Opciones disponibles

Ambos scripts incorporan `set -euo pipefail` y soporte para `-h` / `--help`:

- `scripts/setup.sh --role <hanoil|londres>`: automatiza el despliegue descrito en [Instalación y configuración](03_instalacion_configuracion.md), evitando almacenar contraseñas fijas en el código fuente mediante la variable `EXPORTER_DB_PASS`.
- `scripts/verificar.sh`: permite sobrescribir las direcciones IP por defecto mediante las variables de entorno `HANOIL_IP` (por defecto `172.26.2.61`) y `LONDRES_IP` (por defecto `172.26.2.111`).

## Tareas programadas (`systemd` timers)

Al instalar `prometheus-node-exporter` en Debian 13 junto con `prometheus-node-exporter-collectors`, quedan habilitados los timers de `systemd` para la recolección periódica de métricas textfile (por ejemplo `prometheus-node-exporter-apt.timer` para paquetes pendientes de actualización).

*(Pendiente añadir aquí el detalle de automatización o scripts de despliegue de **Sevilla** y **Roma** cuando estén integrados).*
