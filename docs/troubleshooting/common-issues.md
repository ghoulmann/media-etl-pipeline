# Common Issues

## Sifter Not Processing Files

**Symptom:** Files appear in `/downloads/complete` but don't move

**Solutions:**

1. Check Sifter container status: `docker compose ps sifter`
2. View logs: `docker compose logs sifter`
3. Verify inotify is working: `inotifywait -m -r /path/to/complete`
4. Check file permissions: `ls -la /downloads/complete/`
5. Restart Sifter: `docker compose restart sifter`

## Beets Not Finding Matches

**Symptom:** All files going to `manual_staging/audio_picard`

**Solutions:**

1. Lower confidence threshold (if too strict):

   ```bash
   # In .env
   BEETS_CONFIDENCE=0.75
   docker compose up -d
   ```

2. Verify file quality: MP3s with corrupt metadata may not match
3. Check Beets database: `docker compose exec sifter beets list`
4. Enable debug logging: Add `--debug` to Beets command in sifter container

## Rclone Sync Not Running

**Symptom:** Files not syncing to NAS at scheduled time

**Solutions:**

1. Check Ofelia scheduler status: `docker compose logs ofelia-scheduler`
2. Verify rclone config: `docker compose exec rclone-sync rclone config file`
3. Manually trigger sync: `docker compose exec rclone-sync rclone move /data remote:NAS_Music --min-age 15m`
4. Check file age: `find /ready_to_upload -type f -mmin +15`

## Portainer Can't Connect

**Symptom:** "Cannot connect to socket" error

**Solutions:**

1. Verify socket mount: Check `docker-compose.yml` volume mapping
2. Restart Portainer: `docker compose restart portainer`
3. Check Docker daemon: `docker ps`
4. Verify socket permissions: `ls -la /var/run/docker.sock`

## Landing Page / Docs Not Accessible

**Symptom:** 404 error when accessing via NPM proxy host

**Solutions:**

1. Verify service status: `docker compose ps landing` or `docker compose --profile docs ps docs`
2. Check container logs: `docker compose logs landing`
3. Add proxy host in NPM UI (if not already configured)
4. For docs: Ensure deployed with `--profile docs` flag

See [Troubleshooting: Logs](logs.md) for deeper investigation.
