-- pgbench script: Radius search (geography)
-- Run with: pgbench -f pgbench/radius-search.sql -c 4 -j 2 -T 60 -n -U postgres benchmarkdb

\set x random(6.0, 10.0)
\set y random(45.8, 47.8)

SELECT name FROM benchmark.osm_pois
WHERE ST_DWithin(geom::geography, ST_SetSRID(ST_MakePoint(:x, :y), 4326)::geography, 500)
ORDER BY geom::geography <-> ST_SetSRID(ST_MakePoint(:x, :y), 4326)::geography
LIMIT 20;
