-- pgbench script: Bounding box scan
-- Run with: pgbench -f pgbench/bbox-scan.sql -c 4 -j 2 -T 60 -n -U postgres benchmarkdb

\set xmin random(6.0, 8.0)::numeric + random() * 0.5
\set xmax :xmin + random() * 0.5
\set ymin random(46.0, 47.0)::numeric + random() * 0.3
\set ymax :ymin + random() * 0.3

SELECT count(*) FROM benchmark.osm_buildings
WHERE geom && ST_MakeEnvelope(:xmin, :ymin, :xmax, :ymax, 4326);
