#!/usr/bin/env bash
set -euo pipefail

# Script de verificación remota y local de Sevilla (Prometheus + Grafana + Node Exporter),
# Hanoil (web + exporters), Londres (MariaDB + exporters) y Roma (OPNsense + Node Exporter).
# Uso: ./scripts/verificar.sh [--help]

SEVILLA_IP="${SEVILLA_IP:-127.0.0.1}"
HANOIL_IP="${HANOIL_IP:-172.26.2.61}"
LONDRES_IP="${LONDRES_IP:-172.26.2.111}"
ROMA_IP="${ROMA_IP:-172.26.2.211}"

mostrar_ayuda() {
  cat <<'EOF'
Uso: verificar.sh [opciones]

Opciones:
  -h, --help    Muestra esta ayuda y sale

Variables de entorno opcionales:
  SEVILLA_IP    IP de Sevilla (por defecto: 127.0.0.1)
  HANOIL_IP     IP de Hanoil (por defecto: 172.26.2.61)
  LONDRES_IP    IP de Londres (por defecto: 172.26.2.111)
  ROMA_IP       IP de Roma (por defecto: 172.26.2.211)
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
  local os_tipo="${3:-linux}"
  local metrics
  if ! metrics="$(curl -fsS --max-time 5 "http://${ip}:9100/metrics")"; then
    echo "FAIL [${nombre}] No responde :9100/metrics" >&2
    fallos=$((fallos + 1))
    return
  fi

  local mem_metric="node_memory_MemTotal_bytes"
  if [[ "${os_tipo}" == "freebsd" ]]; then
    mem_metric="node_memory_size_bytes"
  fi

  local faltan=0
  for metrica in node_cpu_seconds_total "${mem_metric}" node_filesystem_size_bytes node_network_receive_bytes_total; do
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

echo "[*] Verificando Sevilla (${SEVILLA_IP})..."
comprobar_node_exporter "Sevilla" "${SEVILLA_IP}" "linux"

if curl -fsS --max-time 5 "http://${SEVILLA_IP}:9090/-/healthy" >/dev/null; then
  echo "OK   [Sevilla] Prometheus (:9090) saludable"
else
  echo "FAIL [Sevilla] Prometheus (:9090) no responde en /-/healthy" >&2
  fallos=$((fallos + 1))
fi

if targets_json="$(curl -fsS --max-time 5 "http://${SEVILLA_IP}:9090/api/v1/targets")"; then
  if python3 -c '
import json, sys
data = json.load(sys.stdin)["data"]["activeTargets"]
expected = {
    "prometheus",
    "sevilla-node",
    "hanoil-node",
    "hanoil-apache",
    "londres-node",
    "londres-mariadb",
    "roma-node",
}
up = {t["labels"].get("job") for t in data if t.get("health") == "up"}
missing = sorted(expected - up)
if missing:
    print("Targets no activos:", ", ".join(missing), file=sys.stderr)
    sys.exit(1)
print(f"OK   [Sevilla] Todos los targets activos en Prometheus ({len(up)}/{len(expected)})")
' <<<"${targets_json}"; then
    :
  else
    fallos=$((fallos + 1))
  fi
else
  echo "FAIL [Sevilla] No se pudo consultar /api/v1/targets en Prometheus" >&2
  fallos=$((fallos + 1))
fi

if curl -fsS --max-time 5 "http://${SEVILLA_IP}:3000/api/health" | grep -q '"database"[[:space:]]*:[[:space:]]*"ok"'; then
  echo "OK   [Sevilla] Grafana (:3000) operativo"
else
  echo "FAIL [Sevilla] Grafana (:3000) no responde saludable" >&2
  fallos=$((fallos + 1))
fi

echo "[*] Verificando Hanoil (${HANOIL_IP})..."
http_code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 5 "http://${HANOIL_IP}/" || true)"
if [[ "${http_code}" == "200" ]]; then
  echo "OK   [Hanoil] Apache2 HTTP (:80) -> ${http_code}"
else
  echo "FAIL [Hanoil] Apache2 HTTP (:80) -> ${http_code:-sin respuesta}" >&2
  fallos=$((fallos + 1))
fi

comprobar_node_exporter "Hanoil" "${HANOIL_IP}" "linux"

if curl -fsS --max-time 5 "http://${HANOIL_IP}:9117/metrics" | grep -q '^apache_up 1$'; then
  echo "OK   [Hanoil] Apache Exporter (:9117) -> apache_up 1"
else
  echo "FAIL [Hanoil] Apache Exporter (:9117) no reporta apache_up 1" >&2
  fallos=$((fallos + 1))
fi

echo "[*] Verificando Londres (${LONDRES_IP})..."
comprobar_node_exporter "Londres" "${LONDRES_IP}" "linux"

if curl -fsS --max-time 5 "http://${LONDRES_IP}:9104/metrics" | grep -q '^mysql_up 1$'; then
  echo "OK   [Londres] MySQLd Exporter (:9104) -> mysql_up 1"
else
  echo "FAIL [Londres] MySQLd Exporter (:9104) no reporta mysql_up 1" >&2
  fallos=$((fallos + 1))
fi

echo "[*] Verificando Roma (${ROMA_IP})..."
comprobar_node_exporter "Roma" "${ROMA_IP}" "freebsd"

if [[ "${fallos}" -gt 0 ]]; then
  echo "[!] Verificación finalizada con ${fallos} fallo(s)." >&2
  exit 1
fi

echo "[+] Verificación completada: Sevilla, Hanoil, Londres y Roma operativos."
