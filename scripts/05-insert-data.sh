#!/bin/sh
set -eu -o pipefail

echo "Step 5: Inserting data into SQLite table..."

# Insert data using the insert-data.sql file
docker exec litestream-app sh -c "
  echo 'Inserting test data...'
  sqlite3 /data/test.db < /insert-data.sql
  echo '✓ Data inserted successfully'
  echo 'Current table contents:'
  sqlite3 /data/test.db 'SELECT * FROM test_table;'
"

echo "✓ Data inserted into database"