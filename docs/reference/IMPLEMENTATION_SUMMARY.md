# Implementation Summary: Video File Handling Improvements

## ✅ What Was Implemented

The Sifter container has been enhanced to close critical gaps in video file handling. All improvements follow the original specification: **"If the script detects video files (MKV/MP4), it moves the entire folder (including subtitles and NFOs) to manual_staging/video_staging."**

---

## Key Improvements

### 1. **Folder Hierarchy Preservation** ✓

- **Before:** Individual video files moved, companion files left behind
- **After:** Entire parent folder moved with all contents intact
- **Impact:** TV show structures (Show/Season/Episode) are preserved; companion metadata moves with video

### 2. **Companion File Inclusion** ✓

- **Before:** Manual work needed to locate .nfo, .srt, .jpg, .png files
- **After:** All files in the folder move together automatically
- **Impact:** tinyMediaManager gets complete content; no need to reference original download folder

### 3. **Whitelisted Extensions** ✓

- **Before:** All files processed without validation
- **After:** Only whitelisted extensions (audio/video) are processed; others skipped
- **Impact:** Defense-in-depth filtering beyond slskd's safety; clear audit trail

### 4. **Mixed Audio/Video Handling** ✓

- **Before:** Audio files in same folder as video could be processed separately
- **After:** Video detection takes precedence; audio files in moved folders skipped
- **Impact:** Prevents duplicate processing; maintains folder integrity

### 5. **Enhanced Logging** ✓

- **Before:** Minimal logging; hard to debug issues
- **After:** Detailed startup config, visual indicators (→, ✓, ✗, ⊘), contextual messages
- **Impact:** Better visibility; easier troubleshooting and verification

---

## File Structure Example

### Before

```text
/watch/My.Show.S01E01/
├── My.Show.S01E01.mkv
├── My.Show.S01E01.nfo    ← LEFT BEHIND
├── My.Show.S01E01.srt    ← LEFT BEHIND
└── poster.jpg             ← LEFT BEHIND

/manual_staging/video_staging/
└── My.Show.S01E01.mkv     ← ONLY VIDEO FILE MOVED
```

### After

```text
/watch/My.Show.S01E01/     ← Empty after processing

/manual_staging/video_staging/My.Show.S01E01/
├── My.Show.S01E01.mkv
├── My.Show.S01E01.nfo     ✓ MOVED
├── My.Show.S01E01.srt     ✓ MOVED
└── poster.jpg             ✓ MOVED
```

---

## Configuration

### Whitelisted Extensions (Hardcoded)

**Video:** `mkv`, `mp4`, `avi`
**Audio:** `mp3`, `flac`, `m4a`, `ogg`, `wma`

Located in [sifter/sifter.sh](../sifter/sifter.sh) lines 11-12. Easy to modify without code changes if future format support needed.

### Paths (Environment-driven via docker-compose.yml)

```yaml
volumes:
  - ${DATA_DIR}/downloads/complete:/watch
  - ${DATA_DIR}/manual_staging:/manual_staging
  - ${NAS_MUSIC_MOUNT}:/mnt/nas/music
```

---

## Log Output Example

```yml
[2024-12-19 14:22:15] ===============================================
[2024-12-19 14:22:15] Sifter started, monitoring /watch
[2024-12-19 14:22:15] Processing slskd downloads from: /watch
[2024-12-19 14:22:15] Allowed video extensions: mkv|mp4|avi
[2024-12-19 14:22:15] Allowed audio extensions: mp3|flac|m4a|ogg|wma
[2024-12-19 14:22:15] ===============================================
[2024-12-19 14:22:45] Detected: /watch/Breaking.Bad.S01E01/Breaking.Bad.S01E01.mkv
[2024-12-19 14:22:45] → Video file detected in folder: Breaking.Bad.S01E01
[2024-12-19 14:22:45]   Action: Moving entire folder to /manual_staging/video_staging (preserves hierarchy & companion files)
[2024-12-19 14:22:46] ✓ Folder moved successfully: Breaking.Bad.S01E01
[2024-12-19 14:22:46]   Companion files (.nfo, .srt, .jpg, .png) included
[2024-12-19 14:22:46]   Next step: tinyMediaManager will process this folder
```

---

## Integration with Pipeline

### Current Data Flow

```text
slskd (/downloads/complete)
    ↓
Sifter (inotify detection)
    ├─ Video files → move ENTIRE folder to /manual_staging/video_staging/
    │                (with hierarchy & companion files)
    │
    └─ Audio files → Beets confidence gate
                    ├─ High confidence → NAS music library
                    └─ Low confidence → /manual_staging/audio_picard/
    ↓
Workbench (Manual Curation)
    ├─ tinyMediaManager processes /manual_staging/video_staging/
    │   (complete folders ready for scraping)
    │
    └─ MusicBrainz Picard processes /manual_staging/audio_picard/
        (low-confidence audio needing metadata review)
    ↓
ready_to_upload (Staging for Sync)
    ↓
Syncer (rclone to NAS)
```

---

## Compatibility Notes

### Docker Compose Changes

**None required.** Implementation uses existing volume mounts and configuration.

### Beets Configuration

**No changes needed.** Beets continues to handle audio via Confidence Gate in [sifter/config.yaml](../sifter/config.yaml).

### tinyMediaManager Setup

**Recommended:** Point TMM to `/manual_staging/video_staging/` to access:

- Complete folder structures (TV show hierarchies preserved)
- All companion files (metadata, subtitles, artwork)
- No need to reference original download folder

---

## Testing Quick Start

### Verify Whitelisting

```bash
# Check logs show which extensions are allowed
docker-compose logs sifter | grep "Allowed"
```

### Test Video File Processing

```bash
# Create test video
mkdir -p /path/to/DATA_DIR/downloads/complete/Test.Video
touch /path/to/DATA_DIR/downloads/complete/Test.Video/Test.Video.mkv
touch /path/to/DATA_DIR/downloads/complete/Test.Video/Test.Video.nfo

# Wait a moment, then verify folder moved
ls -la /path/to/DATA_DIR/manual_staging/video_staging/Test.Video/
# Expected: Shows .mkv and .nfo files present
```

### Test Mixed Content

```bash
# Create mixed folder
mkdir -p /path/to/DATA_DIR/downloads/complete/Mixed
touch /path/to/DATA_DIR/downloads/complete/Mixed/video.mkv
touch /path/to/DATA_DIR/downloads/complete/Mixed/song.mp3
touch /path/to/DATA_DIR/downloads/complete/Mixed/notes.txt

# Verify behavior in logs
docker-compose logs sifter | tail -20
# Expected: Entire folder moved to video_staging; audio skipped
```

---

## Troubleshooting

### Companion Files Missing?

**Check:** Are all files in source folder before close_write event fires?

- Some download managers may write files sequentially
- Solution: Ensure all files are written before Sifter event triggers
- Configure slskd to write complete to folder before notifying

### Folders Not Moving?

**Check logs:**

```bash
docker-compose logs sifter | grep "Failed"
```

**Common causes:**

- Permission denied (check folder ownership)
- Destination already exists (check /manual_staging/video_staging/)
- Disk space full

### Audio Files Being Processed Twice?

**Check logs for timing:**

```bash
docker-compose logs sifter | grep -A2 -B2 "audio"
```

**Expected behavior:** If video detected first, audio skipped with message "Skipping audio file (folder already moved to video staging)"

---

## Documentation Files

New and updated documentation:

1. **[docs/architecture/video-handling.md](../docs/architecture/video-handling.md)** - Comprehensive video workflow guide
2. **[docs/reference/sifter-improvements.md](../docs/reference/sifter-improvements.md)** - Detailed implementation notes
3. **[.github/copilot-instructions.md](.github/copilot-instructions.md)** - Updated project instructions
4. **[README.md](../README.md)** - Updated architecture description

---

## Files Modified

- `sifter/sifter.sh` - Enhanced script with all improvements
- `.github/copilot-instructions.md` - Updated to reflect new capabilities
- `README.md` - Updated architecture section
- `docs/architecture/video-handling.md` - New comprehensive guide
- `docs/reference/sifter-improvements.md` - New implementation notes

---

## Next Steps (Optional)

### Short-term

- Test with various video formats and folder structures
- Monitor logs for any edge cases
- Verify folder structure and companion files intact in `/manual_staging/video_staging`

### Long-term

- Make extension whitelist configurable via `.env`
- Add metrics/monitoring for processing statistics
- Integrate tinyMediaManager into stack as containerized service

---

## Questions?

For detailed information, see:

- **Video handling details:** [docs/architecture/video-handling.md](../docs/architecture/video-handling.md)
- **Implementation notes:** [docs/reference/sifter-improvements.md](../docs/reference/sifter-improvements.md)
- **Architecture overview:** [docs/architecture/overview.md](../docs/architecture/overview.md)
