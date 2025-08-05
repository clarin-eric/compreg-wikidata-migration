#!/bin/bash

SCRIPT_DIR="$( cd "$(dirname $0)" > /dev/null && pwd )"

# Source relevant variables from .env file
eval "$(grep -E '^(DB_HOST|DB_PORT|DB_NAME|DB_USERNAME|DB_PASSWORD)=.+' "${SCRIPT_DIR}/.env")"

if ! [ "${DB_HOST}" ] || ! [ "${DB_PORT}" ] || ! [ "${DB_NAME}" ] || ! [ "${DB_USERNAME}" ] || ! [ "${DB_PASSWORD}" ]; then
	echo "FATAL: The following variables must be set in .env: DB_HOST DB_PORT DB_NAME DB_USERNAME DB_PASSWORD"
	exit 1
fi

PG_PASS_FILE="$( cd "${SCRIPT_DIR}" >/dev/null && pwd )/../.$(date +%Y%m%d%H%M%S)-${RANDOM}.pgpass.tmp"
echo "${DB_HOST}:${DB_PORT}:${DB_NAME}:${DB_USERNAME}:${DB_PASSWORD}" > "${PG_PASS_FILE}"

(cd "${SCRIPT_DIR}" \
	&& COMPREG_PG_PASS="${PG_PASS_FILE}" docker-compose \
	-f 'docker-compose.yml' \
	-f 'docker-compose-client.yml' \
	run --rm client)
# -h 'database' -U "${DB_USERNAME}")
rm "${PG_PASS_FILE}"
