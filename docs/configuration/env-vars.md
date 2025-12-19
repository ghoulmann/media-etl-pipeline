# Environment Variables

## Core Storage Paths

### `DATA_DIR`
**Type:** Absolute path  
**Required:** Yes  
**Default:** None  
**Example:** `/mnt/5tb`

Root directory for all pipeline data (downloads, staging, metadata). Must have at least 1TB free space and be writable by Docker daemon.

### `NAS_MUSIC_MOUNT`
**Type:** Absolute path  
**Required:** Yes (for syncer)  
**Default:** None  
**Example:** `/mnt/tnas/music`

Network-mounted storage for final processed media. Must be mounted on host before deployment.

## GitHub Configuration

### `GITHUB_USERNAME`
**Type:** String  
**Required:** Yes  
**Default:** None  
**Example:** `octocat`

GitHub username for pulling Docker images from GHCR. Use your GitHub username if using a fork.

## Rclone Configuration

### `RCLONE_CONFIG_PATH`
**Type:** Relative path (within `DATA_DIR`)  
**Required:** Yes (for syncer)  
**Default:** `rclone/rclone.conf`

Path to rclone config file. See [rclone Configuration](rclone.md) for setup.

### `RCLONE_REMOTE_NAME`
**Type:** String  
**Required:** Yes (for syncer)  
**Example:** `NAS_Music`

Name of the rclone remote defined in `rclone.conf`.

### `RCLONE_SOURCE_PATH`
**Type:** Path  
**Default:** `/data`

Source path within rclone remote (where files will be moved FROM).

### `RCLONE_DEST_PATH`
**Type:** Path  
**Default:** `remote:NAS_Music`

Destination path within rclone remote (where files will be moved TO).

### `RCLONE_MIN_AGE`
**Type:** Duration (s/m/h/d)  
**Default:** `15m`

Minimum age before syncing (prevents syncing incomplete files). Recommendation: `15m` to avoid partial downloads.

### `RCLONE_DELETE_EMPTY_DIRS`
**Type:** Boolean (yes/no)  
**Default:** `yes`

Delete empty directories after moving files.

### `RCLONE_LOG_LEVEL`
**Type:** String (DEBUG/INFO/NOTICE/ERROR)  
**Default:** `INFO`

Rclone log verbosity.

## Beets Configuration

### `BEETS_CONFIDENCE`
**Type:** Float (0.0–1.0)  
**Default:** `0.90`  
**Recommendation:** 
- 0.90: Strict (home/trusted NAS)
- 0.75: Moderate (good automation balance)
- 0.50: Loose (more automation, more false positives)

Confidence threshold for auto-tagging. Files scoring ≥ threshold auto-upload to NAS; below threshold go to Workbench.

### `BEETS_LIBRARY_PATH`
**Type:** Relative path (within `DATA_DIR`)  
**Default:** `manual_staging/beets_library.db`

Path to Beets music library database (tracks imported metadata).

## Proxy Configuration

### `PROXY_DATA_PATH`
**Type:** Relative path (within `DATA_DIR`)  
**Default:** `nginx-pm/data`

NPM configuration storage (proxy hosts, SSL certs, etc.).

### `PROXY_LETSENCRYPT_PATH`
**Type:** Relative path (within `DATA_DIR`)  
**Default:** `nginx-pm/letsencrypt`

Let's Encrypt certificate storage (if using HTTPS).

## Optional Configurations

See `.env.example` for additional optional variables (scheduler, Portainer credentials, slskd settings, etc.).
