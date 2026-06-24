-- Bounding box filter: Find all buildings in Zurich city center
SELECT name, type
FROM benchmark.osm_buildings
WHERE geom && ST_MakeEnvelope(8.53, 47.36, 8.56, 47.38, 4326)
ORDER BY ST_Area(geom) DESC
LIMIT 100;
