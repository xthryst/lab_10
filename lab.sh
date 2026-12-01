#!/usr/bin/env bash
# Лабораторна: дерево каталогів, файли, копіювання, перевірка email, пошук 404
set -euo pipefail
cd "$(dirname "$0")"
source ./config.env

ROOT="$SURNAME"

# 9. Дерево каталогів та файли з даними студента
mkdir -p "$ROOT/DEE" "$ROOT/SEE" "$ROOT/SSS"

NAME_FILE="$ROOT/DEE/${FIRSTNAME}.txt"
SURNAME_FILE="$ROOT/SSS/${SURNAME}.txt"

printf "%s\n" "$EMAIL" > "$NAME_FILE"
printf "Group: %s | Date: %s\n" "$GROUP" "$DATE" > "$SURNAME_FILE"

# 10. Копіювання файлів у кореневий каталог
cp -f "$NAME_FILE" "$SURNAME_FILE" "$ROOT/"

# 11. Перевірка email регулярним виразом у файлі з ім'ям
EMAIL_REGEX='^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
if grep -Eq "$EMAIL_REGEX" "$NAME_FILE"; then
  echo "[OK] Коректний email знайдено у файлі $NAME_FILE: $(cat "$NAME_FILE")"
else
  echo "[ERROR] Некоректний email у файлі $NAME_FILE" >&2
  exit 1
fi

# 13. Помилки 404 в Apache-логах
if [[ "$LOGFILE" == logs/* ]]; then
  LOG_PATH="./${LOGFILE}"
else
  LOG_PATH="./logs/${LOGFILE}"
fi

if [[ ! -f "$LOG_PATH" ]]; then
  echo "[ERROR] Лог-файл не знайдено: $LOG_PATH" >&2
  exit 1
fi

echo "--- Помилки 404 у файлі $LOG_PATH ---"
ERRORS_404=$(grep -E '(^|[[:space:]"])404([[:space:]]|$)' "$LOG_PATH" || true)
if [[ -n "$ERRORS_404" ]]; then
  printf "%s\n" "$ERRORS_404"
  COUNT_404=$(printf "%s\n" "$ERRORS_404" | wc -l | tr -d ' ')
else
  COUNT_404=0
fi
echo "Кількість помилок 404: $COUNT_404"
