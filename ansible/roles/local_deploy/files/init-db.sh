#!/bin/bash
# Create multiple databases in the same PostgreSQL instance
set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "postgres" <<-EOSQL
    CREATE DATABASE auth_service_db;
    CREATE DATABASE patient_service_db;
EOSQL
