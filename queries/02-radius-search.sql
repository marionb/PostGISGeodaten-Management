-- Radius search: Find all POIs within 1000m of a given point (Bern, Switzerland)
EXPLAIN ANALYZE
SELECT name, fclass,
       ST_Distance(geom, ST_SetSRID(ST_MakePoint(7.4474, 46.9480), 4326)::geography) AS dist_m
FROM benchmark.osm_pois
WHERE ST_DWithin(
    geom::geography,
    ST_SetSRID(ST_MakePoint(7.4474, 46.9480), 4326)::geography,
    1000
)
ORDER BY geom::geography <-> ST_SetSRID(ST_MakePoint(7.4474, 46.9480), 4326)::geography
LIMIT 50;
