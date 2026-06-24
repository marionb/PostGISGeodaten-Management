#!/bin/bash
# This script runs INSIDE the container via docker compose exec.
# It creates indexes after the host has streamed data via COPY.

set -e
DB_NAME="$POSTGRES_DB"
DB_USER="$POSTGRES_USER"

echo "=== Post-load: Creating spatial indexes ==="

psql -U "$DB_USER" -d "$DB_NAME" <<-EOSQL
    CREATE INDEX IF NOT EXISTS idx_roads_geom_gist ON benchmark.osm_roads USING GIST(geom);
    CREATE INDEX IF NOT EXISTS idx_buildings_geom_gist ON benchmark.osm_buildings USING GIST(geom);
    CREATE INDEX IF NOT EXISTS idx_pois_geom_gist ON benchmark.osm_pois USING GIST(geom);
    CREATE INDEX IF NOT EXISTS idx_landuse_geom_gist ON benchmark.osm_landuse USING GIST(geom);
    CREATE INDEX IF NOT EXISTS idx_water_geom_gist ON benchmark.osm_water USING GIST(geom);

    CREATE INDEX IF NOT EXISTS idx_roads_fclass ON benchmark.osm_roads(fclass);
    CREATE INDEX IF NOT EXISTS idx_buildings_type ON benchmark.osm_buildings(type);
    CREATE INDEX IF NOT EXISTS idx_pois_fclass ON benchmark.osm_pois(fclass);

    ANALYZE benchmark.osm_roads;
    ANALYZE benchmark.osm_buildings;
    ANALYZE benchmark.osm_pois;
    ANALYZE benchmark.osm_landuse;
    ANALYZE benchmark.osm_water;
EOSQL

echo "=== Row counts ==="
psql -U "$DB_USER" -d "$DB_NAME" -c "
    SELECT 'roads' AS layer, count(*) FROM benchmark.osm_roads
    UNION ALL
    SELECT 'buildings', count(*) FROM benchmark.osm_buildings
    UNION ALL
    SELECT 'pois', count(*) FROM benchmark.osm_pois
    UNION ALL
    SELECT 'landuse', count(*) FROM benchmark.osm_landuse
    UNION ALL
    SELECT 'water', count(*) FROM benchmark.osm_water;
"

echo "=== Post-load complete! ==="
