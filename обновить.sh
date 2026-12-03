#!/bin/bash
# Обновление сайта RiseSunet на GitHub — одна команда.
# Использование: ./обновить.sh "описание изменений"

cd "$(dirname "$0")"

if [ -z "$1" ]; then
  MSG="обновление сайта $(date '+%d.%m.%Y %H:%M')"
else
  MSG="$1"
fi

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

echo "✅ Готово! Сайт обновится через 1–2 минуты:"
echo "   https://risesunet.github.io/RiseSunet.ru/"
