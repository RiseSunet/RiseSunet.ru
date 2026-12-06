#!/bin/bash
# Обновление сайта RiseSunet на GitHub — одна команда.
#
# ВЕРСИЯ (version.txt) — формат "0.1 s-3" ИЛИ "0.1 r-1":
#   0.1  — номер обновления (редактируй вручную)
#   s-3  — СНАПШОТ: увеличивается автоматически每个 коммит
#   r-1  — РЕЛИЗ: ставишь вручную, скрипт не меняет
#
# Использование: ./обновить.sh "описание изменений"

cd "$(dirname "$0")"

if [ -z "$1" ]; then
  MSG="обновление $(date '+%d.%m.%Y %H:%M')"
else
  MSG="$1"
fi

# --- читаем версию ---
VER=$(cat version.txt | tr -d '\r\n')
echo "📌 Было: $VER"

# --- разбираем: обновление, тип (s или r), номер ---
BASE=$(echo "$VER" | sed -E 's/ (s|r)-[0-9]+//')
TYPE=$(echo "$VER" | sed -E 's/.* (s|r)-[0-9]+/\1/')
NUM=$(echo "$VER" | sed -E 's/.*(s|r)-([0-9]+)/\2/')

# снапшот увеличиваем сами, релиз оставляем как есть
if [ "$TYPE" = "s" ]; then
  NUM=$((NUM + 1))
fi
NEWVER="$BASE $TYPE-$NUM"
echo "$NEWVER" > version.txt
echo "📌 Стало: $NEWVER  ($([ "$TYPE" = s ] && echo 'снапшот' || echo 'релиз'))"

# --- обновляем метки в HTML ---
DATE=$(date '+%d.%m.%Y')
sed -i -E "s/Глубина [0-9]+\.[0-9]+/Глубина $BASE/g; s/Depth [0-9]+\.[0-9]+/Depth $BASE/g" index.html
sed -i -E "s|★ ВЕРСИЯ [^<]+|★ ВЕРСИЯ $NEWVER · обновлено $DATE|g" index.html
sed -i -E "s/ГЛУБИНА [0-9]+\.[0-9]+ — аркадная буровая/ГЛУБИНА $BASE — аркадная буровая/g" games/glubina/index.html
sed -i -E "s|★ ВЕРСИЯ [^<]+|★ ВЕРСИЯ $NEWVER · обновлено $DATE|g" games/glubina/index.html
sed -i -E "s|const VERSION='[^']*'|const VERSION='$NEWVER'|g" games/glubina/index.html

echo "📦 Добавляю изменения..."
git add -A

if git diff --cached --quiet; then
  echo "✅ Изменений нет — нечего коммитить"
  exit 0
fi

echo "💾 Коммит: $MSG"
git commit -m "$MSG"
echo "🚀 Отправляю на GitHub..."
git push origin main

echo "✅ Готово! Версия $NEWVER загружена:"
echo "   https://risesunet.online"
