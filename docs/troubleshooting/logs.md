# Reading Container Logs

## Real-Time Logs

### Via Dozzle (Recommended)

1. Open Dozzle at `http://dozzle.example.local`
2. Select container from dropdown
3. Stream shows live output

### Via Docker CLI

```bash
# Follow logs in real-time
docker compose logs -f <service-name>

# Last 100 lines
docker compose logs --tail 100 <service-name>

# Last 1 hour
docker compose logs --since 1h <service-name>
```

## Service Names

- `sifter` — File detection and auto-tagging
- `proxy` — Nginx Proxy Manager
- `slskd` — Soulseek downloads
- `rclone-sync` — NAS sync operations
- `ofelia-scheduler` — Scheduled tasks (Ofelia)
- `portainer` — Container management
- `dozzle` — Log viewer
- `landing` — Landing page
- `docs` — Documentation server (if `--profile docs`)

## Common Log Patterns

### Sifter Processing File

```yaml
2025-01-01 14:30:45 - Detected: /watch/track01.mp3
2025-01-01 14:30:46 - Running Chromaprint...
2025-01-01 14:30:48 - Beets confidence: 0.92
2025-01-01 14:30:49 - ✓ High confidence match
2025-01-01 14:30:50 - ✓ Moved to NAS
```

### Low Confidence Move

```yaml
2025-01-01 14:31:00 - Detected: /watch/mystery.mp3
2025-01-01 14:31:02 - Beets confidence: 0.65
2025-01-01 14:31:03 - ⚠️ Low confidence
2025-01-01 14:31:04 - ✓ Moved to manual_staging/audio_picard
```

### Rclone Sync

```yml
2025-01-01 03:00:00 - Rclone sync triggered
2025-01-01 03:00:05 - Checking file ages...
2025-01-01 03:00:10 - Moving 5 files to NAS
2025-01-01 03:00:15 - ✓ Transfer complete
2025-01-01 03:00:16 - Deleting local copies
2025-01-01 03:00:20 - ✓ Sync complete
```

## Exporting Logs

```bash
# Save all logs to file
docker compose logs > pipeline-logs.txt

# Save service-specific logs
docker compose logs sifter > sifter-logs.txt
```

See [Common Issues](common-issues.md) for troubleshooting specific errors.
