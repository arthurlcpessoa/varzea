FROM postgres:17-alpine

COPY database/ddl.sql /docker-entrypoint-initdb.d/01_ddl.sql
COPY database/seed_dml.sql /docker-entrypoint-initdb.d/02_seed_dml.sql
