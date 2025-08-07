#!/bin/sh
set -eu -o pipefail

echo "Step 3: Running app container and creating SQLite table..."

# Start app container with schema.sql mounted
docker compose --profile app run --rm -v "$(pwd)/schema.sql:/schema.sql:ro" app sh -c "
  echo 'Creating test database and table...'
  sqlite3 /data/test.db < /schema.sql
  echo '✓ Database and table created successfully'
  sqlite3 /data/test.db '.tables'
"

echo "✓ App container run completed with database and table created"