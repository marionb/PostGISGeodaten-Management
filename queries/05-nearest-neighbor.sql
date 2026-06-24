-- Nearest neighbor: Find closest school to each landmark (KNN)
SELECT p.name AS landmark,
       s.name AS nearest_school,
       ST_Distance(p.geom::geography, s.geom::geography) AS dist_m
FROM benchmark.osm_pois p
CROSS JOIN LATERAL (
    SELECT name, geom
    FROM benchmark.osm_pois
    WHERE fclass = 'school'
    ORDER BY geom <-> p.geom
    LIMIT 1
) s
WHERE p.fclass = 'landmark'
LIMIT 20;
