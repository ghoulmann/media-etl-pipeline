# Custom Workflows

## Modifying Sync Schedule

By default, Rclone syncs daily at 3:00 AM. To change:

### Edit docker-compose.yml

```yaml
rclone-sync:
  labels:
    ofelia.schedule: "@daily"  # Change this
```

### Cron Expressions

- `@daily` — Once per day (3:00 AM)
- `@hourly` — Every hour
- `0 2 * * *` — Custom: 2:00 AM daily
- `0 */6 * * *` — Every 6 hours
- See [Ofelia docs](https://github.com/mcuadros/ofelia) for format

### Redeploy

```bash
docker compose up -d
```

## Custom Confidence Rules

Instead of a single threshold, you could implement:
- Genre-specific confidence (classical = 0.95, pop = 0.80)
- Artist whitelisting (always auto for favorite artists)
- Format-specific thresholds (FLAC stricter than MP3)

Requires modifying Beets config or sifter logic. See [Beets docs](https://beets.io/).

## Notification Integrations

Add alerts when:
- Sifter detects high-volume low-confidence files
- Sync fails
- Storage approaching capacity

Can use webhooks + Discord/Slack bots. Requires custom script integration.

## Advanced: Custom Auto-Tagging

Replace or enhance Beets with:
- **Musicbrainz Picard (CLI):** Headless use
- **AcousticBrainz:** More detailed analysis
- **Vorbis-tags vs ID3:** Different tag formats

See [Troubleshooting: Common Issues](../troubleshooting/common-issues.md) for tuning existing workflows first.
