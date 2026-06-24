-- Generate synthetic POI data for scalability testing (Switzerland bounding box)
INSERT INTO benchmark.osm_pois (fid, name, fclass, geom)
SELECT
    (SELECT COALESCE(MAX(fid), 1000000000) FROM benchmark.osm_pois) + i,
    'SYNTH_POI_' || i,
    CASE floor(random() * 8)::int
        WHEN 0 THEN 'restaurant'
        WHEN 1 THEN 'cafe'
        WHEN 2 THEN 'supermarket'
        WHEN 3 THEN 'school'
        WHEN 4 THEN 'pharmacy'
        WHEN 5 THEN 'bank'
        WHEN 6 THEN 'hotel'
        WHEN 7 THEN 'parking'
    END,
    ST_SetSRID(ST_MakePoint(
        5.95 + (random() * 4.55),
        45.82 + (random() * 2.0)
    ), 4326)
FROM generate_series(1, 1000000) AS i;

CREATE INDEX IF NOT EXISTS idx_pois_synthetic_geom_gist
    ON benchmark.osm_pois USING GIST(geom);

-- Generate synthetic buildings
INSERT INTO benchmark.osm_buildings (fid, name, type, geom)
SELECT
    (SELECT COALESCE(MAX(fid), 2000000000) FROM benchmark.osm_buildings) + i,
    'SYNTH_Building_' || i,
    CASE WHEN random() < 0.5 THEN 'residential' ELSE 'commercial' END,
    ST_Buffer(
        ST_SetSRID(ST_MakePoint(
            5.95 + (random() * 4.55),
            45.82 + (random() * 2.0)
        ), 4326),
        random() * 0.001
    )
FROM generate_series(1, 500000) AS i;

ANALYZE benchmark.osm_pois;
ANALYZE benchmark.osm_buildings;
