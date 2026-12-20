#!/bin/sh
# This script provisions least-privilege TiDB logins, verifies role isolation, and seeds point-in-time restore drill markers.
set -eu

TIDB_HOST="tack-tidb-tidb.tack.svc.cluster.local"
TIDB_PORT="4000"
ROOT_PW="$(tr -d '\r\n' < /run/tidb-root/root)"
if [ -z "$ROOT_PW" ]; then
  echo "missing TiDB root password" >&2
  exit 1
fi

run_root_sql() {
  MYSQL_PWD="$ROOT_PW" mysql --protocol=TCP -h "$TIDB_HOST" -P "$TIDB_PORT" -u root -N -s -e "$1"
}

run_user_sql() {
  user="$1"
  pw="$2"
  sql="$3"
  MYSQL_PWD="$pw" mysql --protocol=TCP -h "$TIDB_HOST" -P "$TIDB_PORT" -u "$user" -N -s -e "$sql"
}

assert_denied() {
  user="$1"
  pw="$2"
  sql="$3"
  if MYSQL_PWD="$pw" mysql --protocol=TCP -h "$TIDB_HOST" -P "$TIDB_PORT" -u "$user" -N -s -e "$sql" >/dev/null 2>&1; then
    echo "expected access denied for $user on query: $sql" >&2
    exit 1
  fi
}

parse_dsn_user() {
  dsn="$(tr -d '\r\n' < "$1")"
  printf '%s' "${dsn%%:*}"
}

parse_dsn_pw() {
  dsn="$(tr -d '\r\n' < "$1")"
  rest="${dsn#*:}"
  printf '%s' "${rest%%@tcp(*}"
}

validate_alnum() {
  case "$1" in
    ""|*[!A-Za-z0-9]*)
      echo "unexpected character in credential value" >&2
      exit 1
      ;;
  esac
}

MIGRATION_VERSION="$(run_root_sql "SELECT COALESCE(MAX(version_id), 0) FROM tack.goose_db_version WHERE is_applied;")"
if [ "$MIGRATION_VERSION" != "5" ]; then
  echo "unexpected TiDB migration version: $MIGRATION_VERSION" >&2
  exit 1
fi

OUTBOX_GROUPS="$(run_root_sql "SELECT COUNT(*) FROM audit.outbox_groups;")"
if [ "$OUTBOX_GROUPS" != "256" ]; then
  echo "unexpected audit.outbox_groups count: $OUTBOX_GROUPS" >&2
  exit 1
fi

provision_login() {
  dsn_file="$1"
  role="$2"
  user="$(parse_dsn_user "$dsn_file")"
  pw="$(parse_dsn_pw "$dsn_file")"
  validate_alnum "$pw"
  run_root_sql "CREATE USER IF NOT EXISTS '${user}'@'%' IDENTIFIED BY '${pw}'; ALTER USER '${user}'@'%' IDENTIFIED BY '${pw}'; GRANT '${role}' TO '${user}'@'%'; SET DEFAULT ROLE '${role}' TO '${user}'@'%';"
  echo "provisioned login ${user} with default role ${role}"
}

provision_login /run/tidb-dsns/tidb_app_dsn tack_app
provision_login /run/tidb-dsns/tidb_audit_writer_dsn tack_audit_writer
provision_login /run/tidb-dsns/tidb_audit_publisher_dsn tack_audit_publisher
provision_login /run/tidb-dsns/tidb_audit_reader_dsn tack_audit_reader
provision_login /run/tidb-dsns/tidb_audit_redactor_dsn tack_audit_redactor
provision_login /run/tidb-dsns/tidb_audit_operator_dsn tack_audit_operator

APP_USER="$(parse_dsn_user /run/tidb-dsns/tidb_app_dsn)"
APP_PW="$(parse_dsn_pw /run/tidb-dsns/tidb_app_dsn)"
READER_USER="$(parse_dsn_user /run/tidb-dsns/tidb_audit_reader_dsn)"
READER_PW="$(parse_dsn_pw /run/tidb-dsns/tidb_audit_reader_dsn)"

run_user_sql "$APP_USER" "$APP_PW" "INSERT INTO audit.pending_events (group_id, event_id, event) VALUES (0, UNHEX('00000000000000000000000000000001'), '{}');"
assert_denied "$APP_USER" "$APP_PW" "SELECT event FROM audit.pending_events WHERE event_id = UNHEX('00000000000000000000000000000001');"
assert_denied "$APP_USER" "$APP_PW" "UPDATE audit.pending_events SET event = '{}' WHERE event_id = UNHEX('00000000000000000000000000000001');"
assert_denied "$APP_USER" "$APP_PW" "DELETE FROM audit.pending_events WHERE event_id = UNHEX('00000000000000000000000000000001');"
assert_denied "$APP_USER" "$APP_PW" "INSERT INTO audit.events (event_id) VALUES (UNHEX('00000000000000000000000000000001'));"

PENDING_COUNT="$(run_user_sql "$READER_USER" "$READER_PW" "SELECT COUNT(created_at) FROM audit.pending_events;")"
if [ "$PENDING_COUNT" != "1" ]; then
  echo "expected reader pending count 1, got $PENDING_COUNT" >&2
  exit 1
fi
assert_denied "$READER_USER" "$READER_PW" "SELECT event FROM audit.pending_events;"

run_root_sql "DELETE FROM audit.pending_events WHERE event_id = UNHEX('00000000000000000000000000000001');"
REMAINING_PENDING="$(run_root_sql "SELECT COUNT(*) FROM audit.pending_events;")"
if [ "$REMAINING_PENDING" != "0" ]; then
  echo "expected 0 pending events after cleanup, got $REMAINING_PENDING" >&2
  exit 1
fi
echo "verified least-privilege role enforcement"

run_root_sql "CREATE DATABASE IF NOT EXISTS restore_drill CHARACTER SET utf8mb4 COLLATE utf8mb4_bin; CREATE TABLE IF NOT EXISTS restore_drill.pitr_markers (marker_key VARCHAR(32) PRIMARY KEY, recorded_at TIMESTAMP(6) NOT NULL); DELETE FROM restore_drill.pitr_markers; INSERT INTO restore_drill.pitr_markers (marker_key, recorded_at) VALUES ('before_cutoff', UTC_TIMESTAMP(6));"
sleep 15
CUTOFF_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf 'PITR_RESTORED_AT=%s\n' "$CUTOFF_UTC"
sleep 15
run_root_sql "INSERT INTO restore_drill.pitr_markers (marker_key, recorded_at) VALUES ('after_cutoff', UTC_TIMESTAMP(6));"
AFTER_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf 'PITR_AFTER_INSERTED_AT=%s\n' "$AFTER_UTC"
