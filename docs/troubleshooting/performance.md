# Performance Tuning

## File Processing Speed

### Bottlenecks

1. **Chromaprint fingerprinting** (~2–5s per file)
   - Depends on audio codec and file size
   - No tuning available; hardware-limited

2. **MusicBrainz queries** (~1–3s per file)
   - Network latency to musicbrainz.org
   - Database hit rate (high-popularity songs are cached)
   - Rate-limiting on free API

3. **File I/O**
   - NAS write speed (network-dependent)
   - Staging drive speed (local)

### Optimization Tips

- **Use SSD for staging drive:** Speeds up read/write operations
- **Stable network:** Low latency to NAS improves sync speed
- **Batch processing:** Let Sifter queue files rather than downloading many simultaneously
- **Monitor resources:** Check CPU/memory via Portainer if processing slows

## Storage Optimization

### Disk Space Management

- **Monitor DATA_DIR size:** `du -sh /mnt/5tb`
- **Check ready_to_upload:** `du -sh /mnt/5tb/manual_staging/ready_to_upload`
- **Trigger sync if full:** `docker compose exec ofelia-scheduler curl -X POST http://localhost:8000/api/tasks/rclone-sync/run` (manual trigger)

### Database Cleanup

Beets library can grow over time:

```bash
# Export library stats
docker compose exec sifter beets stats

# Prune old metadata (advanced)
# See Beets documentation
```

## Network Optimization

### NAS Connection

- Verify NAS is accessible: `ping <nas-ip>`
- Test SMB/NFS: `sudo mount -t nfs <nas-ip>:/export /mnt/test`
- Monitor NAS CPU/memory: Check via NAS admin panel

### Rclone Tuning

Adjust in docker-compose.yml rclone-sync service:

```bash
rclone move /data remote:NAS_Music \
  --checkers=8 \  # Parallel upload threads
  --transfers=4   # Parallel transfers
```

See [Troubleshooting: Performance](performance.md) for more help.
