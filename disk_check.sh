#!/bin/bash
set -u

ALERT_LOG="/var/log/disk_alerts.log"
WARN_THRESHOLD=85
CRIT_THRESHOLD=95
MAIL_TO="admin@example.com"     # <- замените на свой адрес

touch "$ALERT_LOG" 2>/dev/null || {
    echo "Ошибка: нет прав на запись в $ALERT_LOG" >&2
    exit 1
}

printf '%-30s %-6s %-10s\n' "MOUNTPOINT" "USED%" "STATUS"
printf '%-30s %-6s %-10s\n' "------------------------------" "-----" "----------"

while IFS= read -r line; do
    # $1=ФС $2=размер $3=занято $4=свободно $5=% $6=точка монтирования
    mount_point=$(echo "$line" | awk '{print $6}')
    use_pct=$(echo "$line"     | awk '{print $5}' | tr -d '%')

    [[ "$use_pct" =~ ^[0-9]+$ ]] || continue

    status="OK"
    if   (( use_pct >= CRIT_THRESHOLD )); then
        status="CRITICAL"
        msg="[CRITICAL] $mount_point: ${use_pct}% used"
        logger -t disk_check "$msg"
        echo "$(date '+%F %T') $msg" >> "$ALERT_LOG"
        if command -v mail >/dev/null 2>&1; then
            echo "$msg" | mail -s "DISK CRITICAL: $mount_point ${use_pct}%" "$MAIL_TO"
        elif command -v sendmail >/dev/null 2>&1; then
            printf 'To: %s\nSubject: DISK CRITICAL: %s %s%%\n\n%s\n' \
                "$MAIL_TO" "$mount_point" "$use_pct" "$msg" | sendmail -t
        fi
    elif (( use_pct >= WARN_THRESHOLD )); then
        status="WARNING"
        msg="[WARNING] $mount_point: ${use_pct}% used"
        logger -t disk_check "$msg"
        echo "$(date '+%F %T') $msg" >> "$ALERT_LOG"
    fi

    printf '%-30s %-6s %-10s\n' "$mount_point" "${use_pct}%" "$status"
done < <(df -P -x tmpfs -x devtmpfs -x squashfs 2>/dev/null | tail -n +2)

exit 0
