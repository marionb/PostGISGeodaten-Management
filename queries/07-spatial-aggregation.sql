-- Spatial aggregation: Count POIs per landuse type within 500m of schools
SELECT l.fclass AS landuse_type,
       COUNT(p.*) AS poi_count
FROM benchmark.osm_landuse l
JOIN benchmark.osm_pois p
    ON ST_DWithin(l.geom::geography, p.geom::geography, 500)
WHERE EXISTS (
    SELECT 1 FROM benchmark.osm_pois s
    WHERE s.fclass = 'school'
    AND ST_Intersects(s.geom, l.geom)
)
GROUP BY l.fclass
ORDER BY poi_count DESC
LIMIT 20;
