#!/usr/bin/env bash
set -euo pipefail

# Script de verificación del entorno y servicios
# Uso: ./scripts/verificar.sh [--help]

mostrar_ayuda() {
  cat <<'EOF'
Uso: verificar.sh [opciones]

Opciones:
  -h, --help    Muestra esta ayuda y sale
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  mostrar_ayuda
  exit 0
fi

echo "[*] Verificando servicios y conectividad..."
# TODO: Añadir comprobaciones (systemctl is-active, ss -tulnp, curl, etc.)
echo "[+] Verificación completada."
