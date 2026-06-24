-- Distance ordering: Find all cities sorted by distance from Geneva
SELECT p.name, p.fclass,
       ST_Distance(p.geom::geography,
                   ST_SetSRID(ST_MakePoint(6.1432, 46.2044), 4326)::geography) AS dist_m
FROM benchmark.osm_pois p
WHERE p.fclass IN ('town', 'city')
ORDER BY geom::geography <-> ST_SetSRID(ST_MakePoint(6.1432, 46.2044), 4326)::geography
LIMIT 50;
