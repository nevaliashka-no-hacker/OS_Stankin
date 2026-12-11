#!/bin/bash
# /usr/local/bin/create_users.sh — создание пользователей из CSV
set -u

CSV_FILE="${1:-users.csv}"
LOG_FILE="/var/log/create_users.log"
GROUP="users"

# --- Проверки окружения ---
if [[ $EUID -ne 0 ]]; then
    echo "Запускать нужно от root" >&2
    exit 1
fi

if [[ ! -r "$CSV_FILE" ]]; then
    echo "Файл не найден или недоступен: $CSV_FILE" >&2
    exit 1
fi

if [[ -z "${DEFAULT_PASS:-}" ]]; then
    echo "Переменная DEFAULT_PASS не задана" >&2
    exit 1
fi

# Группа users должна существовать (создаём при необходимости)
getent group "$GROUP" >/dev/null || groupadd "$GROUP"

log() { echo "$(date '+%F %T') $*" | tee -a "$LOG_FILE" >&2; }

created=()
skipped=()

# Читаем файл построчно. IFS=';' — разделитель ;, read -r — без интерпретации \
while IFS=';' read -r username firstname lastname home shell || [[ -n "$username" ]]; do
    # Убираем CR (если файл из Windows) и пробелы по краям
    username="${username%$'\r'}"
    # Пропуск пустых строк и комментариев
    [[ -z "${username// }" ]] && continue
    [[ "$username" =~ ^[[:space:]]*# ]] && continue

    # Валидация username (Linux: буква/_, затем буквы/цифры/_/-)
    if [[ ! "$username" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
        log "SKIP (bad name): '$username'"
        skipped+=("$username (некорректное имя)")
        continue
    fi

    # Значения по умолчанию, если поля пустые
    home="${home:-/home/$username}"
    shell="${shell:-/bin/bash}"

    # Проверка существования пользователя
    if getent passwd "$username" >/dev/null; then
        log "SKIP (exists): $username"
        skipped+=("$username")
        continue
    fi

    # Проверка shell
    if [[ ! -x "$shell" ]]; then
        log "SKIP (bad shell '$shell'): $username"
        skipped+=("$username (нет shell)")
        continue
    fi

    # Создаём пользователя
    if useradd -m -d "$home" -s "$shell" -G "$GROUP" -c "$firstname $lastname" "$username"; then
        # Пароль через chpasswd (безопасно, без отображения в ps)
        if printf '%s:%s\n' "$username" "$DEFAULT_PASS" | chpasswd; then
            log "OK: created $username ($home, $shell)"
            created+=("$username")
        else
            log "WARN: $username создан, но пароль не установлен"
            created+=("$username (без пароля)")
        fi
    else
        log "ERROR: не удалось создать $username"
        skipped+=("$username (ошибка useradd)")
    fi
done < "$CSV_FILE"

# --- Итог ---
echo
echo "=== Создано (${#created[@]}) ==="
printf '  %s\n' "${created[@]:-—}"
echo "=== Пропущено (${#skipped[@]}) ==="
printf '  %s\n' "${skipped[@]:-—}"
