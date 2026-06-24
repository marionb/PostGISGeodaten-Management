-- pgbench script: Point lookup benchmark
-- Run with: pgbench -f pgbench/point-lookup.sql -c 4 -j 2 -T 60 -n -U postgres benchmarkdb

\set x random(6.0, 10.0)
\set y random(45.8, 47.8)

SELECT count(*) FROM benchmark.osm_pois
WHERE ST_DWithin(geom, ST_SetSRID(ST_MakePoint(:x, :y), 4326), 0.01);
