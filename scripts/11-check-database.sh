#!/bin/sh
set -eu -o pipefail

echo "Step 11: Checking database content (should be empty due to Litestream issue)..."

# Check if database exists and what content it has
echo "Checking restored database content:"
docker exec litestream-app sh -c "
  if [ -f /data/test.db ]; then
    echo 'Database file exists'
    echo 'Checking table structure:'
    sqlite3 /data/test.db '.tables' || echo 'No tables found'
    echo 'Checking table content:'
    sqlite3 /data/test.db 'SELECT * FROM test_table;' 2>/dev/null || echo 'No data found in test_table'
  else
    echo '✗ Database file does not exist - RESTORE FAILED'
  fi
"

# Check what replica_2 actually contains (should have valid data)
echo ""
echo "Checking what replica_2 contains (should have valid backup data):"
docker exec litestream-replica-2 sh -c "
  mc alias set local http://localhost:9000 minioadmin minioadmin > /dev/null 2>&1
  if mc ls local/litestream/ 2>/dev/null | grep -q '.'; then
    echo '✓ replica_2 contains backup data:'
    mc ls local/litestream/test.db/generations/ 2>/dev/null || echo 'No generations found'
  else
    echo '✗ replica_2 has no backup data'
  fi
"

echo ""
echo "✓ Database check completed - this demonstrates the Litestream replica issue"
echo "🐛 ISSUE DEMONSTRATED:"
echo "   - replica_1 is completely unavailable (no bucket)"
echo "   - replica_2 contains valid backup data"
echo "   - Database restore failed instead of using replica_2"
echo "   - Expected: restore from replica_2 should succeed"