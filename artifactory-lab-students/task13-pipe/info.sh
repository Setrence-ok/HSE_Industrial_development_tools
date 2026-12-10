#!/usr/bin/env bash
# info.sh — выводит контрольную сумму артефакта
# ВПИШИТЕ пароль и название поля для grep:
PASSWORD="241126Qwe"

curl -s -u Setrence:$PASSWORD \
  http://localhost:8081/artifactory/api/storage/myapp-local/myapp/1.0.0/myapp-1.0.0.tar.gz \
  | grep "sha256" | cut -d'"' -f4 | sort -u
