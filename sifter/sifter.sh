#!/bin/bash
set -e

WATCH_DIR="/watch"
AUDIO_STAGING="/manual_staging/audio_picard"
VIDEO_STAGING="/manual_staging/video_staging"
LOG_FILE="/var/log/sifter.log"

# Whitelisted file extensions (slskd default config already filters dangerous files)
# Only media files matching these patterns will be processed
ALLOWED_VIDEO_EXTENSIONS="mkv|mp4|avi"
ALLOWED_AUDIO_EXTENSIONS="mp3|flac|m4a|ogg|wma"

# Create directories if they don't exist
mkdir -p "$AUDIO_STAGING" "$VIDEO_STAGING"

# Logging function
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "==============================================="
log "Sifter started, monitoring $WATCH_DIR"
log "Processing slskd downloads from: $WATCH_DIR"
log "Allowed video extensions: $ALLOWED_VIDEO_EXTENSIONS"
log "Allowed audio extensions: $ALLOWED_AUDIO_EXTENSIONS"
log "==============================================="

inotifywait -m -r -e close_write "$WATCH_DIR" | while read path action file; do
    log "Detected: $path$file"
    
    # Detect and move entire folder for video files
    if [[ "$file" =~ \.($ALLOWED_VIDEO_EXTENSIONS)$ ]]; then
        parent_dir=$(dirname "$path$file")
        folder_name=$(basename "$parent_dir")
        log "→ Video file detected in folder: $folder_name"
        log "  Action: Moving entire folder to $VIDEO_STAGING (preserves hierarchy & companion files)"
        
        if mv "$parent_dir" "$VIDEO_STAGING/$folder_name" 2>/dev/null; then
            log "✓ Folder moved successfully: $folder_name"
            log "  Companion files (.nfo, .srt, .jpg, .png) included"
            log "  Next step: tinyMediaManager will process this folder"
        else
            log "✗ Failed to move folder: $folder_name (may already exist or insufficient permissions)"
        fi
    # Detect and move audio files if they are not in a folder with video files
    elif [[ "$file" =~ \.($ALLOWED_AUDIO_EXTENSIONS)$ ]]; then
        parent_dir=$(dirname "$path$file")
        folder_name=$(basename "$parent_dir")
        
        # Check if this folder was already moved to video_staging
        if [[ -d "$VIDEO_STAGING/$folder_name" ]]; then
            log "⊘ Skipping audio file (folder already moved to video staging): $file"
        else
            log "→ Audio file detected: $file"
            log "  Action: Attempting metadata import via Beets"
            
            if beet import -q "$path$file" 2>/dev/null; then
                log "✓ Audio imported successfully to NAS: $file"
                log "  Metadata: Tagged with MusicBrainz info and organized to music library"
            else
                log "✗ Audio import failed (low confidence match)"
                log "  Action: Moving to $AUDIO_STAGING for manual review via Picard"
                mkdir -p "$AUDIO_STAGING"
                if mv "$path$file" "$AUDIO_STAGING/" 2>/dev/null; then
                    log "✓ Moved to staging: $file"
                else
                    log "✗ Failed to move file to staging"
                fi
            fi
        fi
    else
        log "⊘ Skipping non-media file: $file"
        log "  (Not in allowed extensions or filtered by slskd)"
    fi
done
