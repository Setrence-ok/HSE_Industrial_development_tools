#!/usr/bin/env bash
# pipeline.sh — мини-CI/CD: публикация → деплой → проверка
# Использование: ./pipeline.sh <версия>
set -euo pipefail

VERSION="${1:?Использование: ./pipeline.sh <версия>}"

echo "=== Этап 1: публикация $VERSION ==="
# 1. ВПИШИТЕ вызов скрипта публикации из pro02 с передачей версии:
PASSWORD="241126Qwe"
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"
ART_NAME="myapp-$VERSION.tar.gz"

if [[ "$VERSION" != "$(cat myapp/VERSION)" ]]; then
  echo "Ошибка: файла myapp нет / версии нет" >&2
  exit 1
fi

tar -czf "$ART_NAME" -C myapp .

CODE=$(curl -s -u "Setrence:$PASSWORD" -o /dev/null -w "%{http_code}" \
  -T "$ART_NAME" \
  "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME")

if [[ "$CODE" == "201" ]]; then
  echo "Опубликовано: $REPO/myapp/$VERSION/$ART_NAME"
else
  echo "Ошибка публикации: HTTP $CODE" >&2
  exit 1
fi

echo "=== Этап 2: деплой ==="

versions=$(curl -fsS -u "Setrence:$PASSWORD" "$ART_URL/api/storage/$REPO/myapp/" \
  | grep -o '"uri" : "/[^"]*"' \
  | sed 's#"uri" : "/##; s#"##' \
  | sort -V)

latest=$(echo "$versions" | tail -n 1)
echo "Последняя версия: $latest"

file="myapp-$latest.tar.gz"
curl -fsS -u "Setrence:$PASSWORD" -o "/tmp/$file" \
  "$ART_URL/$REPO/myapp/$latest/$file"

rm -rf deploy && mkdir deploy

tar -xzf "/tmp/$file" -C deploy

echo "Развёрнута версия: $(cat deploy/VERSION)"

echo "=== Этап 3: проверка ==="
ACTUAL=$(cat deploy/VERSION)

if [[ "$VERSION" == "$ACTUAL" ]]; then
  echo "OK: в продуктиве версия $ACTUAL"
else
  echo "ПРОВАЛ: просили $VERSION, а развернулась $ACTUAL" >&2
  exit 1
fi
