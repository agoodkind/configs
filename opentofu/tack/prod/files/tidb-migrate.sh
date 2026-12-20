#!/bin/sh
# This script runs production TiDB schema migrations using root credentials and FoundationDB outbox recording.
set -eu

umask 077
ROOT_PW="$(tr -d '\r\n' < /run/tidb-root/root)"
if [ -z "$ROOT_PW" ]; then
  echo "missing TiDB root password" >&2
  exit 1
fi

printf 'root:%s@tcp(tack-tidb-tidb.tack.svc.cluster.local:4000)/tack' "$ROOT_PW" > /work/DATABASE_URL
unset ROOT_PW

export ENV=production
export TACK_SQL_BACKEND=tidb
export FDB_CLUSTER_FILE=/etc/foundationdb/fdb.cluster
export FDB_TRANSACTION_TIMEOUT=5s
export DATABASE_URL_FILE=/work/DATABASE_URL

exec /server migrate --execute \
  --operator-service tack-tidb-cutover \
  --operator-session "$DEPLOY_COMMIT" \
  --operator-id "$OPERATOR_ID" \
  --operator-email "$OPERATOR_EMAIL" \
  --deploy-commit "$DEPLOY_COMMIT"
