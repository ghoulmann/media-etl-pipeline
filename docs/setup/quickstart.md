# Quick Start Guide

## Prerequisites

- Docker & Docker Compose installed
- 1TB+ available storage
- NAS mounted on host (if using NAS storage)
- rclone configured

## Step 1: Clone & Configure

```bash
git clone https://github.com/YOUR_USERNAME/media-etl-pipeline.git
cd media-etl-pipeline
cp .env.example .env
```

## Step 2: Update .env

Edit `.env` with your values (required **before** `docker-compose up`):

- `DATA_DIR` - your storage location (local disk path for music library)
- `NAS_MUSIC_MOUNT` - your NAS mount point (if using network storage)
- `GITHUB_USERNAME` - your GitHub username (for image builds if needed)
- `RCLONE_*` - your rclone remote configuration (passed to rclone container)

## Step 3: Set Up Rclone

Configure rclone **before** starting the stack (required **before** `docker-compose up`):

```bash
cp rclone/rclone.conf.example rclone/rclone.conf
# Edit and add your credentials
```

See [rclone configuration](../configuration/rclone.md) for detailed setup.

## Step 4: Start Services

```bash
# Start core services
docker-compose up -d

# Optional: Include documentation server
docker-compose --profile docs up -d
```

## Step 5: Verify

```bash
docker-compose ps
docker-compose logs -f
```

Next: [Post-Deployment Configuration](post-deployment.md)
