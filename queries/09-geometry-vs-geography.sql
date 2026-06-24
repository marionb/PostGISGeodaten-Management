-- Geometry vs Geography performance comparison
-- Geography (spheroidal, slower but accurate)
EXPLAIN ANALYZE
SELECT COUNT(*)
FROM benchmark.osm_pois p
WHERE ST_DWithin(
    p.geom::geography,
    ST_SetSRID(ST_MakePoint(7.4474, 46.9480), 4326)::geography,
    5000
);

-- Geometry (planar, fast but requires matching SRID for distance)
EXPLAIN ANALYZE
SELECT COUNT(*)
FROM benchmark.osm_pois p
WHERE ST_DWithin(
    p.geom,
    ST_SetSRID(ST_MakePoint(7.4474, 46.9480), 4326),
    0.05  -- ~5km at mid-latitudes in degrees
);
