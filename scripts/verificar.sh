#!/usr/bin/env bash
set -euo pipefail

# Script de verificación remota de Hanoil (web + exporters) y Londres (MariaDB + exporters).
# Uso: ./scripts/verificar.sh [--help]

HANOIL_IP="${HANOIL_IP:-172.26.2.61}"
LONDRES_IP="${LONDRES_IP:-172.26.2.111}"

mostrar_ayuda() {
  cat <<'EOF'
Uso: verificar.sh [opciones]

Opciones:
  -h, --help    Muestra esta ayuda y sale

Variables de entorno opcionales:
  HANOIL_IP     IP de Hanoil (por defecto: 172.26.2.61)
  LONDRES_IP    IP de Londres (por defecto: 172.26.2.111)
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  mostrar_ayuda
  exit 0
fi

fallos=0

comprobar_node_exporter() {
  local nombre="$1"
  local ip="$2"
  local metrics
  if ! metrics="$(curl -fsS --max-time 5 "http://${ip}:9100/metrics")"; then
    echo "FAIL [${nombre}] No responde :9100/metrics" >&2
    fallos=$((fallos + 1))
    return
  fi

  local faltan=0
  for metrica in node_cpu_seconds_total node_memory_MemTotal_bytes node_filesystem_size_bytes node_network_receive_bytes_total; do
    if ! grep -q "^${metrica}" <<<"${metrics}"; then
      echo "FAIL [${nombre}] Falta métrica ${metrica} en :9100/metrics" >&2
      faltan=1
    fi
  done

  if [[ "${faltan}" -eq 0 ]]; then
    echo "OK   [${nombre}] Node Exporter (:9100) expone CPU, memoria, disco y red"
  else
    fallos=$((fallos + 1))
  fi
}

echo "[*] Verificando Hanoil (${HANOIL_IP})..."
http_code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 5 "http://${HANOIL_IP}/" || true)"
if [[ "${http_code}" == "200" ]]; then
  echo "OK   [Hanoil] Apache2 HTTP (:80) -> ${http_code}"
else
  echo "FAIL [Hanoil] Apache2 HTTP (:80) -> ${http_code:-sin respuesta}" >&2
  fallos=$((fallos + 1))
fi

comprobar_node_exporter "Hanoil" "${HANOIL_IP}"

if curl -fsS --max-time 5 "http://${HANOIL_IP}:9117/metrics" | grep -q '^apache_up 1$'; then
  echo "OK   [Hanoil] Apache Exporter (:9117) -> apache_up 1"
else
  echo "FAIL [Hanoil] Apache Exporter (:9117) no reporta apache_up 1" >&2
  fallos=$((fallos + 1))
fi

echo "[*] Verificando Londres (${LONDRES_IP})..."
comprobar_node_exporter "Londres" "${LONDRES_IP}"

if curl -fsS --max-time 5 "http://${LONDRES_IP}:9104/metrics" | grep -q '^mysql_up 1$'; then
  echo "OK   [Londres] MySQLd Exporter (:9104) -> mysql_up 1"
else
  echo "FAIL [Londres] MySQLd Exporter (:9104) no reporta mysql_up 1" >&2
  fallos=$((fallos + 1))
fi

if [[ "${fallos}" -gt 0 ]]; then
  echo "[!] Verificación finalizada con ${fallos} fallo(s)." >&2
  exit 1
fi

echo "[+] Verificación completada: Hanoil y Londres operativos."
