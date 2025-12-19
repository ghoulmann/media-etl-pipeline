# Technical Specification

## Data Flow Overview

```mermaid
graph LR
    A[Ingest<br/>slskd] --> B[Sifter<br/>Beets + inotify]
    B --> C{Split}
    C -->|High Confidence| D[NAS<br/>Auto]
    C -->|Low Confidence| E[Workbench<br/>Manual]
    E --> F[Outbox<br/>ready_to_upload]
    D --> F
    F --> G[Syncer<br/>Rclone + Ofelia]
    G --> H[NAS<br/>Final Destination]
    I[Monitor<br/>Dozzle + Portainer] -.-> B
    I -.-> C
    I -.-> G
```

## Stages

### 1. Ingest (slskd)

- **Input:** User search queries via web UI
- **Output:** Downloaded files in `/downloads/complete`
- **Key Feature:** Separate `/incomplete` and `/complete` folders prevent race conditions
- **Configuration:** Soulseek account credentials, listening port, download paths

### 2. Sifter (Beets + inotify)

- **Trigger:** inotify detects file in `/downloads/complete`
- **Process:**
  1. Extract audio fingerprint (Chromaprint/fpcalc)
  2. Query MusicBrainz database
  3. Calculate confidence score
  4. Route based on confidence threshold
- **Output:**
  - High confidence → Tag and move to NAS
  - Low confidence → Move to `manual_staging/audio_picard`
  - Video files → Move to `manual_staging/video_staging`
- **Configuration:** `BEETS_CONFIDENCE` threshold

### 3. Workbench (Picard / tinyMediaManager)

- **Input:** Files in manual_staging folders
- **User Tools:**
  - Picard: Fixes audio metadata via MusicBrainz lookup
  - TMM: Scrapes video metadata and NFOs
- **Output:** Corrected files exported to `ready_to_upload`
- **Key Feature:** Human-in-the-loop quality control

### 4. Syncer (Rclone + Ofelia)

- **Trigger:** Scheduled via Ofelia CRON (default: 3:00 AM daily)
- **Safety:** `--min-age 15m` prevents syncing files being actively edited
- **Process:**
  1. Wait for file age ≥ 15 minutes
  2. Move to NAS via rclone
  3. Delete local copy upon success
- **Configuration:** Rclone remote, schedule, min-age

### 5. Monitor (Dozzle + Portainer)

- **Dozzle:** Real-time container log streaming
- **Portainer:** Full container/stack management UI
- **Use Cases:** Debugging, performance monitoring, manual env variable updates

## Key Algorithms

### Confidence Scoring (Beets)

```python
Score = (metadata_match × 0.4) + (fingerprint_match × 0.4) + (release_info_match × 0.2)
Result: 0.0 to 1.0
Decision: Score ≥ BEETS_CONFIDENCE ? "Auto-move" : "Manual review"
```

### Safe Sync (Rclone)

```text
File age check:
  IF file_mtime + MIN_AGE ≤ now:
    MOVE to NAS
    DELETE local
  ELSE:
    SKIP and retry
```

## Storage Architecture

```text
DATA_DIR (staging drive, ~5TB)
├── downloads/
│   ├── incomplete/  (active downloads)
│   └── complete/    (finished, triggers Sifter)
├── manual_staging/
│   ├── audio_picard/    (low-confidence audio)
│   ├── video_staging/   (all video)
│   └── ready_to_upload/ (curated, ready for sync)
├── slskd/
│   └── config/      (Soulseek settings)
├── rclone/
│   └── rclone.conf  (NAS/cloud credentials)
└── ...

NAS_MUSIC_MOUNT (network storage, final destination)
└── music/
    ├── [Artist]/
    │   ├── [Album]/
    │   │   ├── track01.mp3
    │   │   ├── track02.mp3
    │   │   └── cover.jpg
```

## Networking

- **Host Ports:** 80, 81, 443 (via Nginx Proxy Manager only)
- **Internal Network:** `proxy-tier` (bridge)
- **Service Discovery:** By container name (e.g., `slskd:5030`)
- **No cross-service internet:** Services work offline; only proxy connects externally

## Performance Targets

- **File detection:** < 1 second (inotify)
- **Confidence scoring:** 3–5 seconds per file (fingerprinting + MusicBrainz query)
- **Daily sync:** < 5 minutes (depending on file count and NAS speed)
- **Log visibility:** Real-time (Dozzle)

See [Reference: Architecture](architecture.md) for detailed data flow diagrams.
