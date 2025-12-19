# slskd Configuration Guide

## Overview

**slskd** is a modern Soulseek client that handles music downloads for the pipeline. This guide covers configuration for the Media-ETL Pipeline setup.

## Configuration Location

All slskd configuration is persisted in:

```plaintext
${DATA_DIR}/slskd/config/
```

This directory is mounted as a volume in the container at `/app/config` and contains:

- `settings.json` - Main configuration (created automatically on first run)
- `slskd.log` - Application logs

## First-Time Setup

### 1. Start the Container

```bash
docker-compose up -d slskd
```

### 2. Access the Web UI

Navigate to:

```plaintext
http://localhost:5030
```

The first visit may take 10-15 seconds as the application initializes. Monitor startup with:

```bash
docker-compose logs -f slskd
```

### 3. Initial Configuration Steps

Upon first access, you'll be prompted to configure:

1. **Username** - Your Soulseek username (create a free account at [slskd/slskd](https://github.com/slskd/slskd))
2. **Password** - Associated password
3. **Listening Port** - Port for P2P connections (default: 6258)

### 4. Critical Path Settings

Configure download paths to match your setup:

| Path | Purpose | Should Point To |
| --- | --- | --- |
| **Incomplete Downloads** | Active/partial downloads | `${DATA_DIR}/downloads/incomplete` |
| **Complete Downloads** | Finished files (monitored by Sifter) | `${DATA_DIR}/downloads/complete` |

> **IMPORTANT**: The `/complete` directory must match what **Sifter** monitors. Sifter watches this path for new files and processes them through the confidence gate.

## Key Configuration Options

### Search Settings

- **Search Timeout**: How long to wait for search results (default: 5s)
- **Results Per User**: Limit results to prevent overwhelming searches (default: unlimited)

### Connection Settings

- **Concurrent Connections**: How many simultaneous downloads (default: 10, adjust based on bandwidth)
- **Connection Timeout**: Drop idle connections after N seconds (default: 30s)
- **Listening Port**: Port for inbound P2P connections (matches firewall/NAT settings)

### Download Behavior

- **Slot Reservation**: Reserve upload slots for reciprocal downloading
- **User History**: Track download history for resume functionality
- **Automatic Retries**: Retry failed downloads after N minutes

## Monitoring & Logs

### View Application Logs

```bash
docker-compose logs -f slskd
```

### Check Configuration File Directly

```bash
cat ${DATA_DIR}/slskd/config/settings.json
```

> Note: Do not manually edit `settings.json` while slskd is running. Changes made in the UI are automatically persisted.

## Integration with Sifter

The Sifter container monitors the `/complete` downloads directory in real-time:

```plaintext
${DATA_DIR}/downloads/complete
  ├── Artist - Album (FLAC)
  ├── Artist - Album (MP3)
  └── ...
```

When a download finishes:

1. slskd moves it to `/complete`
2. Sifter detects the new folder via `inotify`
3. Sifter uses **Beets** to identify and process the music
4. If high confidence (> 90%), file is auto-renamed/tagged and moved to NAS
5. If low confidence, file goes to `manual_staging/audio_picard` for human review

## Troubleshooting

### Web UI Not Accessible

```bash
# Check if container is running
docker-compose ps slskd

# View recent logs
docker-compose logs slskd --tail=50

# Restart the service
docker-compose restart slskd
```

### Downloads Not Starting

1. Verify **Listening Port** is accessible from internet (firewall/NAT)
2. Check **Username & Password** are correct
3. Allow time for peer discovery (5-10 minutes)
4. Ensure `/incomplete` directory has write permissions: `ls -la ${DATA_DIR}/downloads/`

### Configuration Not Saving

- Do not edit `settings.json` manually while container is running
- Use the web UI at `localhost:5030`
- Changes persist when you click "Save" in the UI

## Advanced Configuration

For additional options and detailed documentation, see:

- **Official Wiki**: [slskd Configuration](https://github.com/slskd/slskd/wiki/Configuration)
- **GitHub Repository**: [slskd/slskd](https://github.com/slskd/slskd)
- **Environment Variables**: [slskd Environment Docs](https://github.com/slskd/slskd#environment-variables)

### Environment Variable Overrides

You can pass environment variables in `docker-compose.yml` to override defaults. Common options:

```yaml
environment:
  - SLSKD_REMOTE_CONFIGURATION=true        # Enable web UI (already set)
  - SLSKD_HTTPS_REQUIRED=false              # Allow HTTP (default)
  - SLSKD_LOG_LEVEL=info                    # Log verbosity
```

## Soulseek Account Setup

1. Create a free account at [slskd/slskd GitHub](https://github.com/slskd/slskd)
2. You will use this username/password in the slskd web UI (Step 3 above)
3. No subscription required for basic downloading

---

**Last Updated**: 2025-12-19  
**Related Components**: [Sifter](../sifter/), [Docker Compose](../docker-compose.yml)
