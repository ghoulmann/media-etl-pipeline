# Sifter Improvements - Implementation Summary

## Overview

The Sifter container has been enhanced to improve video file handling, folder hierarchy preservation, and filtering of non-media files. This document summarizes the changes made and their impact.

---

## Changes Implemented

### 1. Whitelisted File Extensions

**What Changed:**

- Added explicit whitelisting of allowed file extensions for both audio and video
- Extensions are defined as variables at the top of the script for easy customization

**Before:**

```bash
if [[ "$file" =~ \.(mkv|mp4|avi)$ ]]; then
```

**After:**

```bash
ALLOWED_VIDEO_EXTENSIONS="mkv|mp4|avi"
ALLOWED_AUDIO_EXTENSIONS="mp3|flac|m4a|ogg|wma"

if [[ "$file" =~ \.($ALLOWED_VIDEO_EXTENSIONS)$ ]]; then
```

**Benefits:**

- Clear, maintainable list of accepted file types
- Easy to add/remove extensions without modifying the regex
- Reduced risk of processing unwanted files
- Defense-in-depth layer beyond slskd's default filtering

---

### 2. Enhanced Logging

**What Changed:**

- Added startup banner with configuration details
- Improved log messages with visual indicators (→, ✓, ✗, ⊘)
- Structured logging with context and action descriptions
- Better error messages indicating next steps

**Example Log Output:**

```yaml
[2024-12-19 10:15:30] ===============================================
[2024-12-19 10:15:30] Sifter started, monitoring /watch
[2024-12-19 10:15:30] Processing slskd downloads from: /watch
[2024-12-19 10:15:30] Allowed video extensions: mkv|mp4|avi
[2024-12-19 10:15:30] Allowed audio extensions: mp3|flac|m4a|ogg|wma
[2024-12-19 10:15:30] ===============================================
[2024-12-19 10:15:45] Detected: /watch/Show.S01E01/Show.S01E01.mkv
[2024-12-19 10:15:45] → Video file detected in folder: Show.S01E01
[2024-12-19 10:15:45]   Action: Moving entire folder to /manual_staging/video_staging
[2024-12-19 10:15:46] ✓ Folder moved successfully: Show.S01E01
[2024-12-19 10:15:46]   Companion files (.nfo, .srt, .jpg, .png) included
[2024-12-19 10:15:46]   Next step: tinyMediaManager will process this folder
```

**Benefits:**

- Easier debugging and troubleshooting
- Clear visibility into what files are being processed and why
- Better understanding of the pipeline for users

---

### 3. Folder Hierarchy Preservation

**What Changed:**

- Video files now trigger movement of the **entire parent folder**, not just the individual file
- Preserves the complete folder structure including subfolders
- All companion files move with the video

**Before:**

```text
/watch/Show.S01E01/Show.S01E01.mkv → moves to /video_staging/Show.S01E01.mkv
/watch/Show.S01E01/Show.S01E01.nfo → LEFT BEHIND
```

**After:**

```text
/watch/Show.S01E01/
├── Show.S01E01.mkv
├── Show.S01E01.nfo
├── Show.S01E01.srt
└── poster.jpg
    ↓
/manual_staging/video_staging/Show.S01E01/
├── Show.S01E01.mkv
├── Show.S01E01.nfo
├── Show.S01E01.srt
└── poster.jpg
```

**Benefits:**

- Companion files (subtitles, metadata, artwork) are included automatically
- TV show hierarchies (Show/Season/Episode) are preserved
- Reduced manual work in the Workbench
- TMM can process complete folders with all metadata intact

---

### 4. Mixed Audio/Video Handling

**What Changed:**

- When a folder contains both audio and video files, the video detection takes precedence
- Audio files in a folder that's already moved to video_staging are skipped
- Prevents duplicate processing and maintains folder integrity

**Scenario:**

```text
/watch/Mixed.Content/
├── movie.mkv        ← Detected first
├── movie.nfo        
├── soundtrack.mp3   ← Would be skipped if folder moved
└── notes.txt        ← Skipped (non-media)
```

**Behavior:**

1. Video file detected → entire folder moved to video_staging
2. If audio event fires → check if folder already moved → skip audio file

**Log Output:**

```yaml
[2024-12-19 10:15:45] → Video file detected in folder: Mixed.Content
[2024-12-19 10:15:46] ✓ Folder moved successfully
[2024-12-19 10:15:47] Detected: /watch/Mixed.Content/soundtrack.mp3
[2024-12-19 10:15:47] ⊘ Skipping audio file (folder already moved to video staging)
```

**Benefits:**

- Prevents files from being processed twice
- Maintains folder cohesion for TMM
- Reduces confusion in the pipeline

---

### 5. Non-Media File Filtering

**What Changed:**

- Added explicit handling for files that don't match any whitelisted extension
- Clear logging indicating why files are skipped
- Notes that slskd filtering provides first layer of defense

**Implementation:**

```bash
else
    log "⊘ Skipping non-media file: $file"
    log "  (Not in allowed extensions or filtered by slskd)"
fi
```

**Benefits:**

- Defense-in-depth approach (slskd filters dangerous files; Sifter adds validation)
- Clear audit trail of what was considered and rejected
- Prevents accidental processing of unrelated files

---

### 6. Improved Error Handling

**What Changed:**

- Better error messages with specific failure reasons
- Redirect stderr to suppress unnecessary error output (using `2>/dev/null`)
- Logging indicates whether an operation succeeded or failed

**Before:**

```bash
mv "$parent_dir" "$VIDEO_STAGING/" && log "✓ Folder moved" || log "✗ Failed to move folder"
```

**After:**

```bash
if mv "$parent_dir" "$VIDEO_STAGING/$folder_name" 2>/dev/null; then
    log "✓ Folder moved successfully: $folder_name"
    log "  Companion files (.nfo, .srt, .jpg, .png) included"
else
    log "✗ Failed to move folder: $folder_name (may already exist or insufficient permissions)"
fi
```

**Benefits:**

- Clearer failure messages help identify root causes
- Reduced noise in logs from failed operations
- Users know exactly what went wrong and why

---

## Impact on Data Flow

### Before Improvements

```text
slskd downloads
    ↓
Sifter detects file
    ↓
Video files: move individual file to video_staging
Audio files: attempt Beets import
    ↓
Missing companion files; TMM must access original /downloads folder
Duplicate audio file processing possible
```

### After Improvements

```text
slskd downloads (with companion files)
    ↓
Sifter detects file
    ↓
Extension check (whitelist)
    ↓
Video files: move ENTIRE folder to video_staging (with companions)
Audio files (if not in moved folder): attempt Beets import
    ↓
Complete files ready for TMM in video_staging
No duplicate processing; clear audit trail
```

---

## Configuration

### Environment Variables (Optional)

All configuration is currently hardcoded but can be made environment-driven if needed:

```bash
# Current defaults (in sifter.sh)
WATCH_DIR="/watch"
AUDIO_STAGING="/manual_staging/audio_picard"
VIDEO_STAGING="/manual_staging/video_staging"
LOG_FILE="/var/log/sifter.log"

ALLOWED_VIDEO_EXTENSIONS="mkv|mp4|avi"
ALLOWED_AUDIO_EXTENSIONS="mp3|flac|m4a|ogg|wma"
```

### Adding to Environment Configuration

If you want to make these configurable via `.env`:

```bash
# In .env
SIFTER_WATCH_DIR=/watch
SIFTER_AUDIO_STAGING=/manual_staging/audio_picard
SIFTER_VIDEO_STAGING=/manual_staging/video_staging
SIFTER_LOG_FILE=/var/log/sifter.log

SIFTER_ALLOWED_VIDEO_EXTENSIONS="mkv|mp4|avi|mov"
SIFTER_ALLOWED_AUDIO_EXTENSIONS="mp3|flac|m4a|ogg|wma|aac"
```

Then source these in the sifter Dockerfile or script.

---

## Testing Recommendations

### Test Case 1: Single Video File with Companion Files

```bash
# Create test folder
mkdir -p /tmp/test_watch/Movie.2024
cd /tmp/test_watch/Movie.2024
touch Movie.2024.mkv Movie.2024.nfo Movie.2024.srt poster.jpg

# Expected: Entire folder moves to video_staging
# Verify: All files present in destination
```

### Test Case 2: Mixed Audio/Video Folder

```bash
# Create test folder
mkdir -p /tmp/test_watch/Mixed.Collection
cd /tmp/test_watch/Mixed.Collection
touch movie.mkv movie.nfo soundtrack.mp3 notes.txt

# Expected: Entire folder moves to video_staging
# Verify: Audio file not processed separately; check logs
```

### Test Case 3: Audio-Only File

```bash
# Create test folder
mkdir -p /tmp/test_watch/Music.Collection
cd /tmp/test_watch/Music.Collection
touch song.mp3 cover.jpg

# Expected: File processed through Beets (or moved to audio_picard if low confidence)
# Verify: File in either NAS music directory or audio_picard staging
```

### Test Case 4: Non-Media Files

```bash
# Create test folder
mkdir -p /tmp/test_watch/Downloads
cd /tmp/test_watch/Downloads
touch README.txt document.pdf archive.zip

# Expected: All files skipped; logs show they're non-media
# Verify: Files remain in /watch; logs confirm skipping
```

---

## Troubleshooting Guide

### Issue: Companion Files Not Moving

**Symptoms:**

- Video file in video_staging but .nfo/.srt missing

**Causes:**

- File writing still in progress when Sifter processes (close_write event fired too early)
- Permission issues preventing folder move

**Solutions:**

1. Check modification times: `stat /manual_staging/video_staging/*/`
2. Verify permissions: `ls -la /watch`
3. Check Sifter logs for move failures

### Issue: Audio Files in Mixed Folders Being Processed

**Symptoms:**

- Audio file appearing in both video_staging and audio_picard

**Causes:**

- Multiple inotify events firing in sequence
- Check path name collision

**Solutions:**

1. Review Sifter logs for folder detection timing
2. Verify folder names are unique
3. Check if audio event fired after video folder move

### Issue: Sifter Not Processing New Files

**Symptoms:**

- Files in /watch not moving

**Causes:**

- inotifywait not running
- Permission denied on /watch
- close_write event not triggered (file still being written)

**Solutions:**

```bash
# Check if inotifywait is running
docker-compose exec sifter pgrep -f inotifywait

# Verify permissions
docker-compose exec sifter ls -la /watch

# Check logs for errors
docker-compose logs sifter | tail -50
```

---

## Next Steps & Future Enhancements

### Possible Improvements

1. **Configurable Extensions via Environment**
   - Move allowed extensions to `.env` file
   - Allows customization without code changes

2. **Atomic Move Operations**
   - Use `rsync` with atomic flag to ensure complete folder moves
   - Better handling of large folders

3. **Validation Before Move**
   - Check folder size, file count, disk space
   - Confirm all companion files are present before moving

4. **Metrics & Monitoring**
   - Count of files processed per type
   - Processing time tracking
   - Success/failure rates

---

## References

- [Video File Handling Documentation](video-handling.md)
- [Sifter Script](../sifter/sifter.sh)
- [Confidence Gate Architecture](confidence-gate.md)
- [Copilot Instructions](.github/copilot-instructions.md)
