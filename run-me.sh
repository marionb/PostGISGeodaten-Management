#!/bin/bash
set -e

echo "================================================"
echo "  PostGIS Environment"
echo "  for PostgreSQL Conference Talk"
echo "================================================"
echo ""

GPKG="../switzerland.gpkg"
if [ ! -f "$GPKG" ]; then
    echo "ERROR: $GPKG not found."
    exit 1
fi

# 1. Start PostGIS
echo ">>> Step 1: Starting PostGIS..."
docker compose up -d
echo ""

# 2. Wait for PostgreSQL (container-side)
echo ">>> Step 2: Waiting for PostgreSQL..."
until docker compose ps | grep -q "healthy"; do
    sleep 3
done
echo "    PostgreSQL container is healthy!"
echo ""

# 3. Verify host can reach PostgreSQL
echo ">>> Step 3: Verifying host connectivity..."
if command -v pg_isready &>/dev/null; then
    until pg_isready -h localhost -p 5432 -U postgres &>/dev/null; do
        sleep 2
    done
    echo "    Host can reach PostgreSQL (pg_isready)"
else
    echo "    pg_isready not found on host, skipping host check"
fi
echo ""

# 4. Verify PostGIS extension
echo ">>> Step 4: Verifying PostGIS..."
docker compose exec postgres psql -U postgres -d benchmarkdb \
    -c "SELECT 'PostGIS: ' || PostGIS_Full_Version()" -t
echo ""

# 5. Load GPKG data via ogr2ogr from host
echo ">>> Step 5: Loading GPKG data into PostGIS via ogr2ogr..."
for layer_ogr in \
    "gis_osm_roads_free:benchmark.osm_roads" \
    "gis_osm_buildings_a_free:benchmark.osm_buildings" \
    "gis_osm_pois_free:benchmark.osm_pois" \
    "gis_osm_landuse_a_free:benchmark.osm_landuse" \
    "gis_osm_water_a_free:benchmark.osm_water"; do
    src="${layer_ogr%%:*}"
    dst="${layer_ogr##*:}"
    echo "  Loading $src -> $dst ..."
    ogr2ogr -f PostgreSQL "PG:dbname=benchmarkdb host=localhost port=5432 user=postgres password=postgres" \
        "$GPKG" "$src" -nln "$dst" -append -preserve_fid
done
echo ""

# 6. Create spatial indexes
echo ">>> Step 6: Creating spatial indexes..."
docker compose exec postgres bash /scripts/load-switzerland-data.sh
echo ""

# 7. Run benchmark queries
echo ">>> Step 7: Running EXPLAIN ANALYZE benchmarks..."
echo ""

QUERIES=(01-point-in-polygon 02-radius-search 03-bbox-filter \
         04-complex-intersection 05-nearest-neighbor 06-distance-ordering \
         07-spatial-aggregation 08-brin-vs-gist 09-geometry-vs-geography)

for q in "${QUERIES[@]}"; do
    echo "--- Running: ${q} ---"
    docker compose exec -T postgres psql -U postgres -d benchmarkdb \
        -f "/queries/${q}.sql" 2>&1 | tee -a "results/benchmark_$(date +%Y%m%d).log"
    echo ""
done

echo ""
echo "================================================"
echo "  Setup complete!"
echo "================================================"
echo ""
echo "Connect:  docker compose exec postgres psql -U postgres -d benchmarkdb"
echo "Benchmark: docker compose exec postgres bash /pgbench/run-all-benchmarks.sh"
echo "Stop:     docker compose down"
echo ""
