# Video File Handling & Folder Hierarchy

## Overview

The **Sifter** container processes video files detected in the `/watch` directory (which mirrors slskd's `/complete` folder) and routes them to the manual staging area for curation with tinyMediaManager.

## File Detection & Filtering

### Whitelisted Extensions

Only files matching whitelisted extensions are processed. This ensures:
- **Security:** slskd's default config already filters dangerous files; Sifter adds an additional layer
- **Efficiency:** Non-media files are skipped immediately without processing overhead
- **Clarity:** Clear audit trail of what was processed

**Allowed extensions:**
- **Video:** `mkv`, `mp4`, `avi`
- **Audio:** `mp3`, `flac`, `m4a`, `ogg`, `wma`

### Files Filtered by slskd

slskd (Soulseek client) automatically excludes potentially dangerous file types during download, including:
- Executables (`.exe`, `.bin`, `.sh`)
- Archives (`.zip`, `.rar`, `.7z`)
- Scripts (`.bat`, `.cmd`, `.ps1`)
- System files (`.dll`, `.so`, `.dylib`)
- Temporary files (`.tmp`, `.part`)

**Note:** Sifter's whitelist provides defense-in-depth; files already filtered by slskd will not reach Sifter.

---

## Video File Workflow

### 1. Detection

When a video file is detected in the watched directory:

```
/watch/Show.Name.S01E01.1080p/
├── Show.Name.S01E01.1080p.mkv   ← Detected by inotify close_write event
├── Show.Name.S01E01.1080p.nfo   ← Companion file (included automatically)
├── Show.Name.S01E01.1080p.srt   ← Subtitles (included automatically)
└── poster.jpg                     ← Artwork (included automatically)
```

### 2. Folder Preservation

The **entire folder** is moved to `/manual_staging/video_staging`, preserving:
- ✓ Folder structure
- ✓ Subfolder hierarchy (e.g., `Show/Season/Episode`)
- ✓ Companion files (`.nfo`, `.srt`, `.jpg`, `.png`)
- ✓ File timestamps and permissions

**Before:**
```
/watch/Show.Name.S01E01.1080p/
├── Show.Name.S01E01.1080p.mkv
├── Show.Name.S01E01.1080p.nfo
└── Show.Name.S01E01.1080p.srt
```

**After:**
```
/manual_staging/video_staging/Show.Name.S01E01.1080p/
├── Show.Name.S01E01.1080p.mkv
├── Show.Name.S01E01.1080p.nfo
└── Show.Name.S01E01.1080p.srt
```

### 2. Manual Curation

tinyMediaManager is used to manually process and organize video files from `/manual_staging/video_staging`:
- Scans for video files and unmatched content
- Uses companion `.nfo` files for existing metadata (if present)
- Downloads additional metadata (posters, artwork, cast info) from TMDB, TVDB, or IMDB
- Classifies content as movies or TV shows
- Renames and reorganizes according to configured rules
- Generates `.nfo` files compatible with media players and servers
- Moves curated content to `/manual_staging/ready_to_upload`

**Setup:** See [docs/workbench/tools.md](../../workbench/tools.md) for tinyMediaManager installation, configuration, and feature overview.

### 4. Atomic Sync to NAS

The **Syncer** runs on schedule (default: daily at 3 AM):
- Moves curated files from `ready_to_upload` to NAS
- Uses `--min-age 15m` to avoid interfering with manual curation
- Deletes local copy after successful move
- Reclaims disk space

---

## Handling Mixed Content (Audio + Video in Same Folder)

### Scenario

A download folder contains both audio and video files:

```
/watch/Mixed.Content.Folder/
├── movie.mkv           ← Video file
├── movie.nfo           ← Video companion
├── soundtrack.mp3      ← Audio file
└── notes.txt           ← Non-media (skipped)
```

### Behavior

1. **Video file detected first** (inotify event):
   - **Action:** Entire folder moved to `/manual_staging/video_staging`
   - **Result:** All files (including audio) move with the folder

2. **Audio file event** (if fired separately):
   - **Check:** Is the folder already in video_staging? YES
   - **Action:** Skip the audio file
   - **Reason:** Folder is already flagged for video curation via TMM
   - **Logging:** `⊘ Skipping audio file (folder already moved to video staging)`

### Design Rationale

This prevents:
- ✗ Duplicate processing of the same folder
- ✗ Splitting audio and video into separate pipelines
- ✗ Breaking the folder hierarchy during inotify processing

---

## Audio File Workflow

### High-Confidence Match (Beets Import Success)

```
Detected: song.mp3
↓
Check: Beets confidence ≥ BEETS_CONFIDENCE threshold?
↓
YES: Automatically import to NAS music library
  - Rename with metadata
  - Tag ID3/Vorbis comments
  - Organize into artist/album/track structure
```

### Low-Confidence Match (Beets Import Fails)

```
Detected: song.mp3
↓
Check: Beets confidence < BEETS_CONFIDENCE threshold?
↓
NO: Move to /manual_staging/audio_picard
  - Wait for MusicBrainz Picard review
  - Manual metadata lookup and correction
  - Export to ready_to_upload
```

---

## Edge Cases & Handling

### Case 1: Nested Folder Structure (TV Show)

```
/watch/Show.S01/
├── Season 1/
│   ├── Show.S01E01.mkv
│   ├── Show.S01E01.nfo
│   ├── Show.S01E02.mkv
│   └── Show.S01E02.nfo
└── Season 2/
    ├── Show.S02E01.mkv
    └── Show.S02E01.nfo
```

**Behavior:**
- When first video file detected (e.g., `Show.S01E01.mkv`)
- Entire `/watch/Show.S01/` folder moved to `/manual_staging/video_staging/Show.S01/`
- **Result:** Full hierarchy preserved; TMM sees complete show structure

### Case 2: File Without Companion Files

```
/watch/standalone.movie/
└── standalone.movie.mkv   ← Only video, no .nfo/.srt
```

**Behavior:**
- Folder still moved to video_staging
- TMM can download metadata from its sources (TMDB, IMDB)
- Folder remains ready for TMM curation

### Case 3: Invalid/Corrupt File

If a folder move fails (permissions, disk space, invalid path):
- **Logged:** `✗ Failed to move folder (may already exist or insufficient permissions)`
- **Status:** File remains in `/watch` for retry on next inotify event
- **Action Required:** Manual intervention via logs to diagnose issue

---

## Configuration

### Environment Variables

Set in `.env`:

```bash
# Watch directory (mirrors slskd /complete folder)
SIFTER_WATCH_DIR=/watch

# Staging locations
SIFTER_VIDEO_STAGING=/manual_staging/video_staging
SIFTER_AUDIO_STAGING=/manual_staging/audio_picard

# Log file
SIFTER_LOG_FILE=/var/log/sifter.log
```

### Logging

Check Sifter logs for operation details:

```bash
# View real-time logs
docker-compose logs -f sifter

# View log file within container
docker-compose exec sifter tail -f /var/log/sifter.log

# Search for specific events
docker-compose logs sifter | grep "Video file detected"
```

---

## Troubleshooting

### Files Not Moving

1. **Check permissions:**
   ```bash
   docker-compose exec sifter ls -la /watch
   ```

2. **Verify inotify is running:**
   ```bash
   docker-compose exec sifter pgrep -f inotifywait
   ```

3. **Check logs for errors:**
   ```bash
   docker-compose logs sifter | grep "✗"
   ```

### Companion Files Missing After Move

- **Cause:** File was moved before all companion files finished writing
- **Solution:** Use `--min-age 15m` in Syncer (prevents syncing files being edited)
- **Check:** Verify folder size before/after move

### Mixed Audio/Video Not Handled Correctly

- **Expected:** Entire folder moves with video file; audio not processed separately
- **If different:** Check logs for folder-already-moved messages
- **Verify:** Inspect `/manual_staging/video_staging` to confirm folder contents

---

## References

- [Workbench Tools Guide](../workbench/tools.md) - Setup and configuration for Picard and tinyMediaManager
- [Confidence Gate Architecture](confidence-gate.md)
- [Data Flow Overview](data-flow.md)
- [Sifter Configuration](../configuration/beets.md)
