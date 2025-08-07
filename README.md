# Litestream Replica Issue Reproduction

This project reproduces a critical Litestream issue where database restoration fails when one replica is unavailable, even though other replicas contain valid backup data. The issue demonstrates a possible issue in the fallback logic of Litestream's restore process.

## Issue Description

**Problem**: When Litestream is configured with multiple replicas and one replica becomes completely unavailable (storage failure, network issues, etc.), the restore operation fails entirely instead of falling back to healthy replicas that contain valid backup data.

**Root Cause**: Litestream's restore logic doesn't properly handle replica failures during the restore process. When the first replica in the configuration fails, Litestream terminates the restore operation without attempting to use alternative replicas.

**Impact**: This can lead to data loss scenarios where valid backups exist but cannot be restored due to the failure of a single replica endpoint.

## Reproduction Phases

### Phase 1: Setup and Initial Replication (Steps 1-6)
**Goal**: Establish working environment with successful replication to multiple replicas

1. **Environment Setup** (`01-pull-and-build.sh`)
   - Pull MinIO container images
   - Build custom app container with Litestream and SQLite
   - Multi-architecture support (arm64/amd64)

2. **Replica Infrastructure** (`02-start-replicas.sh`)
   - Start two MinIO containers (replica_1, replica_2) with health checks
   - Auto-create "litestream" buckets via `MINIO_DEFAULT_BUCKETS`
   - Wait for containers to be healthy before proceeding

3. **Database Creation** (`03-create-database.sh`)
   - Create SQLite database with test table
   - Uses mounted schema.sql file for reproducible setup
   - Verify table creation success

4. **Litestream Activation** (`04-start-app-with-litestream.sh`)
   - Start app container with Litestream configuration
   - Begin real-time replication to both replicas
   - Litestream configured with named replicas to avoid conflicts

5. **Data Population** (`05-insert-data.sh`)
   - Insert test data using mounted insert-data.sql
   - 3 records with timestamps for verification
   - Confirm data insertion success

6. **Replication Verification** (`06-check-replicas.sh`)
   - Verify both replica_1 and replica_2 contain backup data
   - Check MinIO bucket contents via mc client
   - Wait for replication sync to complete

### Phase 2: Failure Simulation (Steps 7-9)
**Goal**: Simulate real-world storage failure scenario

7. **Application Shutdown** (`07-stop-app-remove-volume.sh`)
   - Stop app container and remove database volume
   - Simulates primary database loss requiring restore

8. **Replica Failure** (`08-stop-replica1-remove-volume.sh`)
   - Completely remove replica_1 container and volume
   - Uses `docker compose rm -f --volumes` for complete cleanup
   - Simulates storage system failure

9. **Failed Replica Restart** (`09-start-replica1-check-empty.sh`)
   - Restart replica_1 with fresh storage
   - **Completely remove litestream bucket** to simulate corruption/failure
   - Verify replica_1 has no backup data (simulating complete storage loss)
   - replica_2 remains healthy with valid backup data

### Phase 3: Issue Demonstration (Steps 10-11)
**Goal**: Demonstrate the restore failure despite healthy replica availability

10. **Restore Attempt** (`10-start-app.sh`)
    - Start new app container (fresh database volume, no data)
    - Attempt restore with `litestream restore -if-db-not-exists -if-replica-exists`
    - **Failure occurs**: `NoSuchBucket` error from replica_1
    - Litestream fails to fallback to replica_2

11. **Issue Verification** (`11-check-database.sh`)
    - **Result**: Database file does not exist (restore failed)
    - **Evidence**: replica_2 still contains valid backup generations
    - **Problem**: Healthy replica ignored due to first replica failure

## Expected vs Actual Behavior

### Expected Behavior ✅
- Litestream should attempt restore from replica_1
- When replica_1 fails, fallback to replica_2
- Database successfully restored from replica_2
- Application continues normally with recovered data

### Actual Behavior ❌
- Litestream attempts restore from replica_1
- replica_1 fails with `NoSuchBucket` error
- **Litestream terminates without trying replica_2**
- Database remains non-existent despite replica_2 having valid data
- Data effectively lost despite healthy backup availability

## Technical Details

### Error Message
```
time=2025-08-07T22:14:45.643Z level=ERROR msg="failed to run"
error="cannot fetch generations: NoSuchBucket: The specified bucket does not exist
status code: 404, request id: 18599BD8E1E9E393"
```

### Configuration
- **Litestream Version**: v0.3.13
- **Replica Configuration**: Two named S3-compatible replicas
- **Storage Backend**: MinIO containers
- **Restore Command**: `litestream restore -if-db-not-exists -if-replica-exists`

### Project Structure

```
.
├── docker-compose.yml          # Multi-container orchestration
├── Dockerfile                  # Multi-arch app container
├── litestream.yml             # Dual-replica configuration
├── schema.sql                 # Database schema definition
├── insert-data.sql           # Test data set
├── scripts/                  # 11-step reproduction sequence
│   ├── 01-pull-and-build.sh        # Environment setup
│   ├── 02-start-replicas.sh        # MinIO infrastructure
│   ├── 03-create-database.sh       # Database initialization
│   ├── 04-start-app-with-litestream.sh  # Replication start
│   ├── 05-insert-data.sh           # Data population
│   ├── 06-check-replicas.sh        # Replication verification
│   ├── 07-stop-app-remove-volume.sh     # Database loss simulation
│   ├── 08-stop-replica1-remove-volume.sh # Replica failure
│   ├── 09-start-replica1-check-empty.sh  # Failed replica restart
│   ├── 10-start-app.sh             # Restore attempt
│   ├── 11-check-database.sh        # Issue demonstration
│   └── cleanup.sh                  # Environment reset
└── README.md
```

## Quick Reproduction

Run all steps in sequence:
```sh
./scripts/01-pull-and-build.sh
./scripts/02-start-replicas.sh
./scripts/03-create-database.sh
./scripts/04-start-app-with-litestream.sh
./scripts/05-insert-data.sh
sleep 10  # Allow replication to complete
./scripts/06-check-replicas.sh
./scripts/07-stop-app-remove-volume.sh
./scripts/08-stop-replica1-remove-volume.sh
./scripts/09-start-replica1-check-empty.sh
./scripts/10-start-app.sh  # This will fail
./scripts/11-check-database.sh  # Shows the issue
```

## Cleanup

Reset entire environment:
```sh
./scripts/cleanup.sh
```

## Components

- **App Container**: Alpine Linux + Litestream v0.3.13 + SQLite CLI
- **Replica Containers**: Bitnami MinIO with auto-bucket creation
- **Networking**: Docker Compose bridge network
- **Volumes**: Separate persistence for app data and each replica
- **Health Checks**: MinIO containers with curl-based liveness probes

## Potential Solutions

This reproduction helps identify areas for Litestream improvement:

1. **Replica Fallback Logic**: Implement proper failover to healthy replicas
2. **Error Handling**: Distinguish between temporary and permanent replica failures
3. **Retry Mechanisms**: Add configurable retry policies for replica access
4. **Restore Strategy Options**: Allow users to specify restore behavior preferences
