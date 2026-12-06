#!/bin/bash
# Обновление сайта RiseSunet на GitHub — одна команда.
# Версия формата: 0.1 s/r-2
#   0.1 — номер обновления (редактируй version.txt вручную)
#   r-2 — номер релиза (редактируй version.txt вручную)
#   s   — номер снапшота (увеличивается АВТОМАТИЧЕСКИ каждый коммит)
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
echo "📌 Текущая версия: $VER"

# --- увеличиваем номер снапшота (s) ---
# формат: 0.1 s/r-2  →  0.1 s/r-3
NUM=$(echo "$VER" | sed -E 's/.*r-([0-9]+).*/\1/')
BASE=$(echo "$VER" | sed -E 's/ s\/r-[0-9]+//')
NEWNUM=$((NUM + 1))
NEWVER="$BASE s/r-$NEWNUM"
echo "$NEWVER" > version.txt
echo "📌 Новая версия: $NEWVER"

# --- обновляем метки в HTML ---
DATE=$(date '+%d.%m.%Y')
# карточка игры на главной
sed -i -E "s/Глубина [0-9]+\.[0-9]+/Глубина $BASE/g; s/Depth [0-9]+\.[0-9]+/Depth $BASE/g" index.html
# метка на главной (overset)
sed -i -E "s|★ ВЕРСИЯ [^<]+|★ ВЕРСИЯ $NEWVER · обновлено $DATE|g" index.html
# заголовок и метка в игре
sed -i -E "s/ГЛУБИНА [0-9]+\.[0-9]+ — аркадная буровая/ГЛУБИНА $BASE — аркадная буровая/g" games/glubina/index.html
sed -i -E "s|★ ВЕРСИЯ [^<]+|★ ВЕРСИЯ $NEWVER · обновлено $DATE|g" games/glubina/index.html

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

echo "✅ Готово! Версия $NEWVER загружена на сайт:"
echo "   https://risesunet.online"
