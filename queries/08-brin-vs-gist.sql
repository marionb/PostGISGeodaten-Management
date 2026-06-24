-- BRIN vs GiST comparison query (run with each index enabled)
-- First, try with BRIN:
-- SET enable_indexscan = on;
-- SET enable_bitmapscan = on;
--
-- Compare:
-- GiST: CREATE INDEX idx_roads_geom_gist ON benchmark.osm_roads USING GIST(geom);
-- BRIN: CREATE INDEX idx_roads_geom_brin ON benchmark.osm_roads USING BRIN(geom);

EXPLAIN (ANALYZE, BUFFERS, TIMING)
SELECT COUNT(*)
FROM benchmark.osm_roads r
WHERE r.geom && ST_MakeEnvelope(7.0, 46.5, 8.5, 47.5, 4326);

-- For BRIN comparison, also try with pages_per_range tuning:
-- CREATE INDEX idx_roads_geom_brin_32 ON benchmark.osm_roads USING BRIN(geom) WITH (pages_per_range = 32);
-- CREATE INDEX idx_roads_geom_brin_128 ON benchmark.osm_roads USING BRIN(geom) WITH (pages_per_range = 128);
