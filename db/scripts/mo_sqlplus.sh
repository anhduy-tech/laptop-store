#!/usr/bin/env bash
# Mo SQL*Plus trong container (UTF-8 de hien thi tieng Viet). Sau do go: @/tmp/laptop-db/<duong dan file>
docker exec -it -e LANG=C.UTF-8 -e LC_ALL=C.UTF-8 -e NLS_LANG=AMERICAN_AMERICA.AL32UTF8 oracle26ai sqlplus /nolog
