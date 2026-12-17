#!/usr/bin/env bash
set -euo pipefail

# Script principal de despliegue / configuración
# Uso: sudo ./scripts/setup.sh [--help]

mostrar_ayuda() {
  cat <<'EOF'
Uso: setup.sh [opciones]

Opciones:
  -h, --help    Muestra esta ayuda y sale
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  mostrar_ayuda
  exit 0
fi

if [[ "${EUID}" -ne 0 ]]; then
  echo "ERROR: Este script debe ejecutarse como root (usa sudo)." >&2
  exit 1
fi

echo "[*] Iniciando despliegue..."
# TODO: Añadir pasos de instalación y copia de ficheros desde config/
echo "[+] Despliegue completado."
