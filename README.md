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

```bash

cp docker/.env-template docker/.env

# IMPORTANT: edit docker/.env and set a password for the database user

# Generate the SQL...
./csv-to-sql.sh ccr-wikidata.csv > compregWikidataUpdate.sql

# Make a database backup

(cd /home/deploy && ./control.sh compreg backup)

# Send the update SQL to the database:
cat compregWikidataUpdate.sql | docker/pgclient.sh -T
```