-- Point-in-polygon: Which landuse polygon contains this coordinate?
SELECT p.name, p.fclass
FROM benchmark.osm_pois p
JOIN benchmark.osm_landuse l
    ON ST_Contains(l.geom, p.geom)
WHERE p.fclass = 'restaurant'
LIMIT 100;
