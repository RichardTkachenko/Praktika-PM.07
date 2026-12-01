#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

WORK="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$WORK/config.env"

mkdir -p "$WORK/out" "$WORK/backups" "$WORK/logs"
LOG="$WORK/logs/run.log"
STAMP="$(date +%Y%m%d_%H%M%S)"

log() { printf '%s [%s] %s\n' "$(date -Is)" "$1" "$2" >> "$LOG"; }
trap 'rc=$?; log ERROR "exit=$rc"; exit "$rc"' ERR

db_query() {
    "$CLIENT" --defaults-file="$AUTH" --batch --raw --skip-column-names --database="$DB" --execute="$1"
}

dump_db() {
    "$DUMP" --defaults-file="$AUTH" --single-transaction --default-character-set=utf8mb4 --result-file="$1" "$DB"
}

run_task() {
    file="$WORK/out/expiring-medicines.csv"
    summary="$WORK/out/expiring-medicines-summary.txt"

    printf 'name,expires_on,quantity\n' > "$file"
    db_query "$(cat <<SQL
SELECT CONCAT('"',REPLACE(name,'"','""'),'",',DATE_FORMAT(expires_on,'%Y-%m-%d'),',',quantity)
FROM medicines
WHERE expires_on BETWEEN '$AS_OF' AND DATE_ADD('$AS_OF',INTERVAL 7 DAY)
ORDER BY id;
SQL
)" >> "$file"

    rows=$(( $(wc -l < "$file") - 1 ))
    total=$(db_query "SELECT COALESCE(SUM(quantity),0) FROM medicines WHERE expires_on BETWEEN '$AS_OF' AND DATE_ADD('$AS_OF',INTERVAL 7 DAY);")
    printf 'date=%s\nrows=%s\ntotal_quantity=%s\n' "$AS_OF" "$rows" "$total" > "$summary"

    log INFO "csv=$file rows=$rows"
    log INFO "summary=$summary total_quantity=$total"
}

log INFO "START db=$DB"
run_task
log INFO "END result=OK"
exit 0
