#!/bin/bash
set -e

echo "=== Initializing PostGIS benchmark database ==="

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    CREATE EXTENSION IF NOT EXISTS postgis;
    CREATE EXTENSION IF NOT EXISTS postgis_topology;

    CREATE SCHEMA IF NOT EXISTS benchmark;
    SET search_path TO benchmark, public;

    CREATE TABLE IF NOT EXISTS osm_roads (
        fid BIGINT PRIMARY KEY,
        osm_id BIGINT,
        code INTEGER,
        fclass VARCHAR(64),
        name VARCHAR(255),
        ref VARCHAR(64),
        oneway VARCHAR(16),
        maxspeed INTEGER,
        layer INTEGER,
        bridge VARCHAR(16),
        tunnel VARCHAR(16),
        geom GEOMETRY(LINESTRING, 4326)
    );

    CREATE TABLE IF NOT EXISTS osm_buildings (
        fid BIGINT PRIMARY KEY,
        osm_id BIGINT,
        code INTEGER,
        fclass VARCHAR(64),
        name VARCHAR(255),
        type VARCHAR(64),
        geom GEOMETRY(MULTIPOLYGON, 4326)
    );

    CREATE TABLE IF NOT EXISTS osm_pois (
        fid BIGINT PRIMARY KEY,
        osm_id BIGINT,
        code INTEGER,
        fclass VARCHAR(64),
        name VARCHAR(255),
        geom GEOMETRY(POINT, 4326)
    );

    CREATE TABLE IF NOT EXISTS osm_landuse (
        fid BIGINT PRIMARY KEY,
        osm_id BIGINT,
        code INTEGER,
        fclass VARCHAR(64),
        name VARCHAR(255),
        geom GEOMETRY(MULTIPOLYGON, 4326)
    );

    CREATE TABLE IF NOT EXISTS osm_water (
        fid BIGINT PRIMARY KEY,
        osm_id BIGINT,
        code INTEGER,
        fclass VARCHAR(64),
        name VARCHAR(255),
        geom GEOMETRY(MULTIPOLYGON, 4326)
    );

    GRANT ALL PRIVILEGES ON SCHEMA benchmark TO $POSTGRES_USER;
    GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA benchmark TO $POSTGRES_USER;

    ALTER SCHEMA benchmark OWNER TO $POSTGRES_USER;
EOSQL

echo "=== Schema created successfully ==="
echo "=== PostGIS benchmark database initialized! ==="
