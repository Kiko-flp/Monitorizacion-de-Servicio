# Guía de uso de la plantilla

> **Nota:** Esta guía es solo de referencia para cuando copies `plantilla/` a un nuevo repositorio. **Puedes eliminar este archivo (`GUIA_PLANTILLA.md`) y cualquier carpeta o `.md` que no necesites en tu proyecto.**

## ¿Para qué sirve cada carpeta?

| Carpeta | Propósito | ¿Se puede eliminar? |
| :--- | :--- | :--- |
| **`puntos/`** | Documentación modular del proyecto dividida en apartados (`01` a `07`). Puedes añadir, renombrar o borrar los `.md` que no apliquen. | Sí (si el proyecto es muy pequeño y te basta con el `README.md`). |
| **`scripts/`** | Scripts de despliegue automático (`setup.sh`) y comprobación (`verificar.sh`). Incluyen cabecera `set -euo pipefail` y `--help`. | Sí (si tu proyecto es solo teórico o no lleva scripts). |
| **`config/`** | Ficheros de configuración reales o comentados (incluye `config/telegram/` con plantilla de bot `systemd`, `.env` y menú `/start`, y puedes añadir `nginx/`, `nftables/`, `systemd/`, etc.). | Sí (si no hay ficheros de configuración que guardar; también puedes borrar solo `config/telegram/` si no usas bot). |
| **`img/`** | Capturas de pantalla, esquemas de red, diagramas y gráficas de rendimiento enlazadas desde el `README.md` o `puntos/`. | Sí (si no vas a incluir imágenes). |
| **`.github/workflows/`** | Workflow de GitHub Actions (`ci.yml`) que valida automáticamente que existen los archivos base, la sintaxis Bash (`bash -n`) y que no hay claves `.pem`/`.key`/`.env` ni tokens expuestos. | Sí (si no quieres validación automática en GitHub Actions). |

## Archivos base en la raíz

- **`README.md`**: portada del proyecto (prerrequisitos, esquema de infraestructura/servicios, índice y uso rápido).
- **`LICENSE`**: licencia GNU GPL-3.0.
- **`.gitignore`**: evita subir secretos (`.env`, `.key`, `.pem`, `rclone.conf`), logs, capturas `.pcap` y backups.
- **`.env.example`**: plantilla de variables de entorno sin credenciales reales (**puedes eliminarlo** si el proyecto no usa variables de entorno).
