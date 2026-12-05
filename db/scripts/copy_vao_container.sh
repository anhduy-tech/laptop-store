#!/usr/bin/env bash
# Chep thu muc db vao container Oracle (chay tu thu muc goc cua repo)
set -e
docker exec -u 0 oracle26ai rm -rf /tmp/laptop-db
docker cp db oracle26ai:/tmp/laptop-db
echo "Da chep vao /tmp/laptop-db. Mo SQL*Plus bang scripts/mo_sqlplus.sh"
