#!/bin/bash

SCRIPT_DIR="$( cd "$(dirname $0)" > /dev/null && pwd )"
COMPOSE_DIR="${COMPOSE_DIR:-$(pwd)}"

if [[ -e "${COMPOSE_DIR}/docker-compose.yml" ]]; then
	echo "Compose directory: ${COMPOSE_DIR}"
else
	echo "Error: no valid compose dir"
	exit 1
fi

# Source relevant variables from .env file
eval "$(grep -E '^(DB_HOST|DB_PORT|DB_NAME|DB_USERNAME|DB_PASSWORD)=.+' "${COMPOSE_DIR}/.env")"

if ! [ "${DB_HOST}" ] || ! [ "${DB_PORT}" ] || ! [ "${DB_NAME}" ] || ! [ "${DB_USERNAME}" ] || ! [ "${DB_PASSWORD}" ]; then
	echo "FATAL: The following variables must be set in .env: DB_HOST DB_PORT DB_NAME DB_USERNAME DB_PASSWORD"
	exit 1
fi

PG_PASS_FILE="$(mktemp -d)/.$(date +%Y%m%d%H%M%S)-${RANDOM}.pgpass.tmp"
echo "${DB_HOST}:${DB_PORT}:${DB_NAME}:${DB_USERNAME}:${DB_PASSWORD}" > "${PG_PASS_FILE}"

COMPOSE_OPTS=()
while getopts ":T" option; do
   case $option in
      T) # no-TTY
         COMPOSE_OPTS+=("-T")
   esac
done


(cd "${COMPOSE_DIR}" \
	&& COMPREG_PG_PASS="${PG_PASS_FILE}" docker-compose \
	-f 'docker-compose.yml' \
	-f "${SCRIPT_DIR}/docker-compose-client.yml" \
	run "${COMPOSE_OPTS[@]}" --rm client)
# -h 'database' -U "${DB_USERNAME}")
rm "${PG_PASS_FILE}"
