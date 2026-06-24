#!/usr/bin/env python3
"""
Stream GeoPackage data directly into Postgres via COPY.
No intermediate files - pipes data through psql.

Usage:
    python3 stream-gpkg-to-postgres.py switzerland.gpkg
"""

import sqlite3
import struct
import subprocess
import sys
import os

PSQL_CMD = [
    "docker", "compose", "exec", "-T", "postgres",
    "psql", "-U", "postgres", "-d", "benchmarkdb"
]

LAYERS = [
    {
        "gpkg": "gis_osm_roads_free",
        "pg": "benchmark.osm_roads",
        "cols": ["fid", "osm_id", "code", "fclass", "name", "ref",
                 "oneway", "maxspeed", "layer", "bridge", "tunnel", "geom"],
        "types": ["bigint", "bigint", "int", "text", "text", "text",
                  "text", "int", "int", "text", "text", "geometry"]
    },
    {
        "gpkg": "gis_osm_buildings_a_free",
        "pg": "benchmark.osm_buildings",
        "cols": ["fid", "osm_id", "code", "fclass", "name", "type", "geom"],
        "types": ["bigint", "bigint", "int", "text", "text", "text", "geometry"]
    },
    {
        "gpkg": "gis_osm_pois_free",
        "pg": "benchmark.osm_pois",
        "cols": ["fid", "osm_id", "code", "fclass", "name", "geom"],
        "types": ["bigint", "bigint", "int", "text", "text", "geometry"]
    },
    {
        "gpkg": "gis_osm_landuse_a_free",
        "pg": "benchmark.osm_landuse",
        "cols": ["fid", "osm_id", "code", "fclass", "name", "geom"],
        "types": ["bigint", "bigint", "int", "text", "text", "geometry"]
    },
    {
        "gpkg": "gis_osm_water_a_free",
        "pg": "benchmark.osm_water",
        "cols": ["fid", "osm_id", "code", "fclass", "name", "geom"],
        "types": ["bigint", "bigint", "int", "text", "text", "geometry"]
    },
]


def extract_wkb_hex(gpkg_blob):
    if gpkg_blob is None:
        return None
    if gpkg_blob[0:2] != b'GP':
        return None
    flags = gpkg_blob[3]
    if (flags >> 3) & 1:
        return None
    env_indicator = ((flags >> 1) & 1) * 2 + ((flags >> 2) & 1)
    header_size = 8 + env_indicator * 16
    return gpkg_blob[header_size:].hex()


def escape_copy(val, col_type):
    if val is None:
        return "\\N"
    if isinstance(val, bytes):
        val = val.decode("utf-8", errors="replace")
    if col_type in ("bigint", "int"):
        return str(int(val))
    if col_type in ("real", "double"):
        return str(float(val))
    s = str(val).replace("\\", "\\\\").replace("\t", "\\t").replace("\n", "\\n").replace("\r", "\\r")
    return s


def stream_layer(conn, layer_def):
    gpkg_table = layer_def["gpkg"]
    pg_table = layer_def["pg"]
    cols = layer_def["cols"]
    types = layer_def["types"]
    geom_idx = cols.index("geom")

    select_cols = ", ".join(f'"{c}"' for c in cols)
    cursor = conn.execute(f"SELECT {select_cols} FROM {gpkg_table}")
    total = 0
    batch = []

    col_list = ", ".join(cols)
    copy_sql = f"COPY {pg_table} ({col_list}) FROM STDIN WITH DELIMITER E'\\t' NULL '\\N'"

    proc = subprocess.Popen(
        PSQL_CMD + ["-c", copy_sql],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=False
    )

    while True:
        rows = cursor.fetchmany(5000)
        if not rows:
            break
        for row in rows:
            parts = []
            for i, col in enumerate(cols):
                val = row[i]
                if col == "geom":
                    wkb_hex = extract_wkb_hex(val)
                    if wkb_hex is None:
                        parts.append(b"\\N")
                    else:
                        parts.append(wkb_hex.encode())
                else:
                    escaped = escape_copy(val, types[i])
                    parts.append(escaped.encode("utf-8"))
            batch.append(b"\t".join(parts) + b"\n")
            total += 1

            if len(batch) >= 500:
                proc.stdin.writelines(batch)
                proc.stdin.flush()
                batch = []

    if batch:
        proc.stdin.writelines(batch)
        proc.stdin.flush()

    proc.stdin.write(b"\\.\n")
    proc.stdin.close()
    proc.wait()

    if proc.returncode != 0:
        err = proc.stderr.read().decode()
        print(f"  ERROR loading {gpkg_table}: {err}")
    else:
        print(f"  {gpkg_table}: {total:,} rows loaded")

    return proc.returncode == 0


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)

    gpkg_path = sys.argv[1]
    if not os.path.exists(gpkg_path):
        print(f"ERROR: GPKG not found: {gpkg_path}")
        sys.exit(1)

    conn = sqlite3.connect(gpkg_path)
    print("=== Streaming GPKG data to PostGIS ===")

    success = True
    for layer in LAYERS:
        ok = stream_layer(conn, layer)
        if not ok:
            success = False

    conn.close()

    if success:
        print("=== All layers loaded successfully! ===")
    else:
        print("=== Some layers failed! ===")
        sys.exit(1)


if __name__ == "__main__":
    main()
