#!/usr/bin/env sh
# Ejecuta cada tests/*_test.oskl en la VM de Oskel.
#   OSKEL=/ruta/a/oskel ./pruebas.sh
# Si OSKEL_STDLIB no está definido, busca ../Oskel/std junto al proyecto.
set -eu

RAIZ=$(cd "$(dirname "$0")" && pwd)
OSKEL=${OSKEL:-oskel}

if [ -z "${OSKEL_STDLIB:-}" ]; then
    for candidato in "$RAIZ/../Oskel/std" "$RAIZ/../../Oskel/std"; do
        if [ -d "$candidato" ]; then
            OSKEL_STDLIB="$candidato"
            break
        fi
    done
fi
export OSKEL_STDLIB
export OSKEL_MODULE_ROOT="$RAIZ/src"

estado=0
for prueba in "$RAIZ"/tests/*_test.oskl; do
    echo "== $(basename "$prueba")"
    if ! "$OSKEL" "$prueba"; then
        estado=1
    fi
done
exit "$estado"
