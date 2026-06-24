-- Complex intersection: Find roads that cross water bodies
SELECT r.name AS road_name, r.fclass AS road_type,
       w.name AS water_name, w.fclass AS water_type
FROM benchmark.osm_roads r
JOIN benchmark.osm_water w
    ON ST_Intersects(r.geom, w.geom)
WHERE w.fclass = 'lake'
  AND r.fclass IN ('primary', 'secondary', 'tertiary')
LIMIT 100;
