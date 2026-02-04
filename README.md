# Component Registry CCR -> WikiData migration

## Getting started

### Testing
```bash

cp docker/.env-template docker/.env

# IMPORTANT: edit docker/.env and set a password for the database user

# Start in foreground, quit (CTRL-C) once database has been initialized
(cd docker && docker-compose up)

# DB created, start in background
(cd docker && docker-compose up -d)

# Restore database backup
./docker/restore.sh '/my/compreg/backups/compreg-backup.sqlz'

# Optional: connect Postgres client for testing
./docker/pgclient.sh

# Generate the SQL...
./csv-to-sql.sh ccr-wikidata.csv > compregWikidataUpdate.sql

# Or send the update SQL directly to the database:
./csv-to-sql.sh ccr-wikidata.csv | docker/pgclient.sh -T
```

### Applying on production

This uses the `pgclient.sh` script of the [compose_compreg](https://gitlab.com/CLARIN-ERIC/compose_compreg)
project.

```sh

# Generate the SQL...
./csv-to-sql.sh "${WORKDIR}/ccr-wikidata.csv" > "${WORKDIR}/compregWikidataUpdate.sql"

# Make a database backup

(cd /home/deploy && ./control.sh compreg backup)

# Send the update SQL to the database:
bash '/home/deploy/compreg/compose_compreg/clarin/pgclient.sh' -T < "${WORKDIR}/compregWikidataUpdate.sql"
```
