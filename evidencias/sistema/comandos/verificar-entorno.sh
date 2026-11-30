#!/usr/bin/env bash
# Verificación reproducible del entorno — Studio Valenur
# Solo lectura: no modifica archivos, base de datos ni estado de Git.
# Uso: bash aevidencias/sistema/comandos/verificar-entorno.sh
# Opcional: export DB_ROOT_PASSWORD='<credencial de desarrollo>' para incluir conteos de BD.

set -uo pipefail

API_URL="${API_URL:-http://localhost:3000}"

echo "=== Repositorio (fecha: $(date -u +%Y-%m-%dT%H:%M:%SZ)) ==="
echo "Rama:       $(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'n/d')"
echo "HEAD:       $(git rev-parse --short HEAD 2>/dev/null || echo 'n/d')"
echo "Commits:    $(git rev-list --count HEAD 2>/dev/null || echo 'n/d')  (usar HEAD, no --all)"
echo "Archivos:   $(git ls-files | wc -l | tr -d ' ') versionados"

echo
echo "=== API en ${API_URL} ==="
health_status=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "${API_URL}/health" 2>/dev/null || echo 'sin respuesta')
echo "GET /health -> ${health_status}"
if [ "${health_status}" = "200" ]; then
  echo "Cuerpo: $(curl -s --max-time 5 "${API_URL}/health")"
fi

for ruta in /api/products /api/orders /api/notifications /api/notification-recipients; do
  codigo=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "${API_URL}${ruta}" 2>/dev/null || echo 'sin respuesta')
  echo "GET ${ruta} -> ${codigo} (esperado 401 sin sesión)"
done

echo
echo "=== Base de datos ==="
if [ -z "${DB_ROOT_PASSWORD:-}" ]; then
  echo "Omitida. Para incluirla: export DB_ROOT_PASSWORD='<credencial de desarrollo>'"
  echo "La credencial de desarrollo está en docker-compose.yml; nunca pegar secrets en las evidencias."
else
  docker exec -i bodega-db mariadb -uroot -p"${DB_ROOT_PASSWORD}" bodega_valenur -e "
  SELECT
    (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='bodega_valenur') AS tablas,
    (SELECT COUNT(*) FROM information_schema.table_constraints
      WHERE constraint_schema='bodega_valenur' AND constraint_type='FOREIGN KEY') AS fks,
    (SELECT COUNT(*) FROM tb_permissions WHERE is_active=1) AS permisos_activos,
    (SELECT COUNT(*) FROM information_schema.triggers WHERE trigger_schema='bodega_valenur') AS triggers,
    (SELECT COUNT(DISTINCT action_code) FROM tb_order_email_recipients) AS acciones_aviso;" \
    2>/dev/null || echo "No se pudo consultar. Verificar que el contenedor bodega-db esté activo."
fi

echo
echo "=== Fin de la verificación ==="
