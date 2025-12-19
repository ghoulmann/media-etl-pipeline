# slskd (Soulseek) Configuration

## First-Time Setup

1. Open `http://slskd.example.local` (or direct IP + port if not proxied)
2. Create or login to Soulseek account
3. Configure download paths:
   - **Incomplete:** Point to `/app/downloads/incomplete` (inside container)
   - **Complete:** Point to `/app/downloads/complete` (inside container)

## Essential Settings

| Setting | Value | Notes |
| --- | --- | --- |
| **Username** | Your Soulseek username | Create free account at slsknet.org |
| **Password** | Your Soulseek password | Not stored in .env; set via UI |
| **Download Folder** | `/app/downloads/complete` | Maps to host `/downloads/complete` |
| **Incomplete Folder** | `/app/downloads/incomplete` | Maps to host `/downloads/incomplete` |
| **Listen Port** | 50000 (default) | Can customize in UI |

## Post-Download Workflow

1. **Download Complete:** File appears in `/downloads/complete`
2. **Sifter Detects:** inotify trigger starts processing
3. **Check Results:**
   - High confidence → Moved to NAS ✓
   - Low confidence → Moved to `manual_staging/audio_picard` → User opens Picard
   - Video → Moved to `manual_staging/video_staging` → User opens TMM

See [Common Issues](../troubleshooting/common-issues.md) if downloads not appearing.

## Performance Tips

- Disable bandwidth limits if on LAN
- Increase connection slots for faster downloads (if available on Soulseek account)
- Monitor Dozzle logs for Sifter performance

See [Architecture: Ingest Stage](../architecture/overview.md#1-ingest-stage-acquisition) for more details.
