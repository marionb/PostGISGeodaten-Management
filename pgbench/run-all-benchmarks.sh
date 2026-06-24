#!/bin/bash
set -e

DB="benchmarkdb"
USER="postgres"
RESULTS="/results/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$RESULTS"

echo "=== Running pgbench benchmarks ==="
echo "Results will be saved to: $RESULTS"

for script in point-lookup bbox-scan radius-search; do
    echo ""
    echo "--- Benchmark: $script ---"

    for clients in 1 4 8 16; do
        echo "  Clients: $clients"
        pgbench -f "/pgbench/${script}.sql" \
            -c "$clients" -j "$clients" -T 30 \
            -n -U "$USER" "$DB" \
            > "$RESULTS/${script}_c${clients}.txt" 2>&1
    done
done

echo ""
echo "=== Creating summary ==="
echo "Benchmark Results - $(date)" > "$RESULTS/SUMMARY.txt"
echo "========================" >> "$RESULTS/SUMMARY.txt"
echo "Hardware: $(grep 'model name' /proc/cpuinfo | head -1)" >> "$RESULTS/SUMMARY.txt"
echo "Memory: $(free -h | grep Mem | awk '{print $2}')" >> "$RESULTS/SUMMARY.txt"
echo "PostGIS Version: $(psql -U $USER -d $DB -t -c 'SELECT PostGIS_Full_Version();')" >> "$RESULTS/SUMMARY.txt"
echo "" >> "$RESULTS/SUMMARY.txt"
grep -h "tps" "$RESULTS"/*.txt >> "$RESULTS/SUMMARY.txt"

cat "$RESULTS/SUMMARY.txt"
echo ""
echo "=== All benchmarks complete ==="
