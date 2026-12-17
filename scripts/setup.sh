#!/usr/bin/env bash
set -euo pipefail

# Script de despliegue para los nodos monitorizados (Hanoil y Londres) en Debian 13.
# Uso:
#   sudo ./scripts/setup.sh --role hanoil
#   sudo EXPORTER_DB_PASS="<CONTRASENA_SEGURA>" ./scripts/setup.sh --role londres

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ROLE=""

mostrar_ayuda() {
  cat <<'EOF'
Uso: setup.sh --role <hanoil|londres> [opciones]

Opciones:
  --role <rol>  Rol del servidor a desplegar: hanoil (Apache2) o londres (MariaDB)
  -h, --help    Muestra esta ayuda y sale

Variables de entorno (solo para --role londres):
  EXPORTER_DB_PASS   Contraseña para el usuario 'exporter'@'localhost' en MariaDB
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      mostrar_ayuda
      exit 0
      ;;
    --role)
      ROLE="${2:-}"
      shift 2
      ;;
    *)
      echo "ERROR: Opción desconocida: $1" >&2
      mostrar_ayuda >&2
      exit 1
      ;;
  esac
done

if [[ -z "${ROLE}" ]]; then
  echo "ERROR: Debes indicar --role hanoil o --role londres." >&2
  mostrar_ayuda >&2
  exit 1
fi

if [[ "${EUID}" -ne 0 ]]; then
  echo "ERROR: Este script debe ejecutarse como root (usa sudo)." >&2
  exit 1
fi

desplegar_hanoil() {
  echo "[*] Desplegando nodo Hanoil (Apache2 + Node Exporter + Apache Exporter)..."
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y apache2 prometheus-node-exporter prometheus-apache-exporter curl

  a2enmod status
  install -m 0644 "${REPO_ROOT}/config/hanoil/index.html" /var/www/html/index.html

  systemctl enable --now apache2 prometheus-node-exporter prometheus-apache-exporter
  systemctl restart apache2 prometheus-apache-exporter
  echo "[+] Despliegue de Hanoil completado."
}

desplegar_londres() {
  local db_pass="${EXPORTER_DB_PASS:-}"
  if [[ -z "${db_pass}" ]]; then
    echo "ERROR: Define EXPORTER_DB_PASS para crear el usuario 'exporter'@'localhost' en MariaDB." >&2
    exit 1
  fi

  echo "[*] Desplegando nodo Londres (MariaDB + Node Exporter + MySQLd Exporter)..."
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y mariadb-server prometheus-node-exporter prometheus-mysqld-exporter curl

  systemctl enable --now mariadb prometheus-node-exporter

  local db_pass_sql="${db_pass//\'/\'\'}"
  mariadb -e "CREATE USER IF NOT EXISTS 'exporter'@'localhost' IDENTIFIED BY '${db_pass_sql}'; GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'localhost'; FLUSH PRIVILEGES;"

  local sock
  sock="$(mariadb -Nse "SHOW VARIABLES LIKE 'socket';" | awk '{print $2}')"

  cat > /var/lib/prometheus/.my.cnf <<EOF
[client]
user=exporter
password=${db_pass}
socket=${sock}
EOF
  chown prometheus:prometheus /var/lib/prometheus/.my.cnf
  chmod 0600 /var/lib/prometheus/.my.cnf

  install -m 0644 "${REPO_ROOT}/config/londres/prometheus-mysqld-exporter.default" /etc/default/prometheus-mysqld-exporter

  systemctl enable --now prometheus-mysqld-exporter
  systemctl restart prometheus-mysqld-exporter
  echo "[+] Despliegue de Londres completado."
}

case "${ROLE}" in
  hanoil)
    desplegar_hanoil
    ;;
  londres)
    desplegar_londres
    ;;
  *)
    echo "ERROR: Rol no soportado '${ROLE}'. Usa 'hanoil' o 'londres'." >&2
    exit 1
    ;;
esac
