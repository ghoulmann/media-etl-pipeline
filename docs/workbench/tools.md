# Workbench Tools: Manual Media Curation

The **Workbench** stage uses industry-standard, open-source tools for manual curation of media that didn't pass the Sifter's automated gates. This guide covers the tools used and their alternatives.

---

## Overview

### The Workbench Pipeline

Files reach the Workbench when:

- **Audio files:** Beets confidence score falls below the configured threshold
- **Video files:** All videos (regardless of confidence) for metadata scraping and organization

### Tool Selection by Media Type

| Media Type | Primary Tool | Purpose | License | Setup |
| ------------ | -------------- | --------- | --------- | ------- |
| **Audio** | MusicBrainz Picard | Metadata lookup & tagging | Open Source | Host machine |
| **Video** | tinyMediaManager | Metadata scraping & organization | Freemium (OSS) | Host machine |

---

## Audio: MusicBrainz Picard

### Overview

**Picard** is the official MusicBrainz tagger—an open-source tool for identifying and correcting music metadata.

- **Official Site:** https://picard.musicbrainz.org/
- **Repository:** https://github.com/metabrainz/picard
- **License:** GPL v2 (Open Source)
- **Cost:** Free

### What Picard Does

1. **Audio Fingerprinting:** Uses acoustic fingerprinting (Chromaprint/AcoustID) to identify songs even with incorrect filenames
2. **Metadata Lookup:** Queries MusicBrainz database for correct metadata (artist, album, track, year, etc.)
3. **Tag Writing:** Embeds metadata into ID3 tags (MP3) or Vorbis comments (FLAC, OGG)
4. **File Renaming:** Renames files according to configurable patterns
5. **Batch Processing:** Can process multiple files/folders efficiently

### Picard Workflow in Media-ETL

**Input:** `/manual_staging/audio_picard/` (low-confidence Beets matches)

**Steps:**

1. Open Picard on host machine
2. Drag folder(s) from `/manual_staging/audio_picard/` to Picard
3. Click **Lookup** (MusicBrainz online search) or **Scan** (use AcoustID fingerprinting)
4. Review suggested matches and corrections
5. Confirm metadata is correct
6. Click **Save** to write tags and export to Outbox
7. Configure Picard's Outbox to point to `/manual_staging/ready_to_upload`

**Output:** `/manual_staging/ready_to_upload/` (ready for Syncer to move to NAS)

### Installation

**Linux:**

```bash
sudo apt install picard
```

**macOS:**

```bash
brew install picard
```

**Windows:**
Download from https://picard.musicbrainz.org/downloads/

**Docker (Optional):**
Community Docker images available, though not officially maintained. For host-based deployment, direct installation is recommended.

### Configuration for Media-ETL

**Key Settings:**

1. **Options → Metadata:**
   - Enable "Use track relationships" (for better metadata)
   - Enable "Preserve existing tags" (optional, if re-processing)

2. **Options → File Naming:**
   - Set pattern: `$albumartist/$album%aunique{}/$track $title`
   - Matches Beets library structure for consistency

3. **Options → Profiles:**
   - Create custom profile for Outbox destination: `/manual_staging/ready_to_upload`
   - Configure "Save to Outbox" to automatically move files after tagging

### Alternatives to Picard

| Tool | Type | License | Pros | Cons |
| ------ | ------ | --------- | ------ | ------ |
| **MusicBrainz Picard** | Tagger | OSS | Best fingerprinting; official MusicBrainz; batch processing | Requires MusicBrainz account for fingerprinting |
| **beets** | CLI Tagger | OSS | Scriptable; already in pipeline | Less interactive; no GUI |
| **TagLib** | Library | OSS | Fast; multi-format | Requires coding; no UI |
| **foobar2000** | Player+Tagger | Freeware | Powerful plugins; customizable | Windows-primary; UI steep learning curve |
| **MediaInfo** | Inspector | OSS | Shows detailed metadata | Read-only; no tagging |

**Recommendation:** Stick with **Picard** for Media-ETL. It's purpose-built for MusicBrainz integration and handles batch workflows well.

---

## Video: tinyMediaManager (TMM)

### Overview

**tinyMediaManager** is an open-source media management tool for scraping metadata and organizing TV shows and movies.

- **Official Site:** https://www.tinymediamanager.org/
- **Repository:** https://github.com/tinyMediaManager/tinyMediaManager
- **License:** Open Source (free core functionality; optional premium features)
- **Cost:** Free for OSS; premium license available ($19.99/year)

### What TMM Does

1. **Metadata Scraping:** Fetches metadata from TMDB (The Movie Database), IMDB, TVDB
2. **Poster/Artwork:** Downloads posters, banners, and artwork
3. **File Organization:** Renames and reorganizes files into show/movie structures
4. **NFO Creation:** Generates `.nfo` files with metadata for media players
5. **Duplicate Detection:** Identifies and manages duplicate files
6. **Batch Processing:** Processes entire folder hierarchies

### TMM Workflow in Media-ETL

**Input:** `/manual_staging/video_staging/` (all video files with companion files intact)

**Steps:**

1. Open tinyMediaManager on host machine
2. Add `/manual_staging/video_staging/` as a data source
3. Let TMM scan for new/unmatched files
4. For each file/folder:
   - Review auto-matched metadata
   - Search and correct if needed
   - Confirm poster/artwork
   - Verify `.nfo` generation
5. Click **Rename & Clean** to apply changes
6. Configure TMM to move processed content to `/manual_staging/ready_to_upload`

**Output:** `/manual_staging/ready_to_upload/` (ready for Syncer to move to NAS)

### Installation

**Linux (Debian/Ubuntu):**

```bash
wget https://www.tinymediamanager.org/download/tmm_linux-amd64.tar.gz
tar -xzf tmm_linux-amd64.tar.gz
cd tinyMediaManager
./tinyMediaManager.sh
```

**macOS:**
Download DMG from https://www.tinymediamanager.org/downloads/

**Windows:**
Download EXE from https://www.tinymediamanager.org/downloads/

**Docker (Community):**
Community Docker images available (not officially maintained). Direct installation recommended for stability.

### Open Source vs Premium License

#### Open Source (Free)

✓ Metadata scraping from TMDB, TVDB, IMDB
✓ Poster/artwork downloads
✓ File renaming and organization
✓ `.nfo` file generation
✓ Batch processing
✓ TV show and movie support
✓ Export functionality

#### Premium Features ($19.99/year)

✓ Priority support
✓ Advanced filtering and search
✓ Offline metadata database (pre-downloaded)
✓ Faster metadata retrieval
✓ Additional subtitle/artwork sources

**For Media-ETL:** The **free OSS version is sufficient**. All core functionality needed for batch processing is included.

### Configuration for Media-ETL

**Key Settings:**

1. **Data Source:**
   - Add: `/manual_staging/video_staging`
   - Enable automatic folder monitoring

2. **Metadata Providers:**
   - Primary: TMDB (The Movie Database)
   - Secondary: TVDB (for TV shows)
   - Fallback: IMDB

3. **File Naming:**
   - Movies: `$T ($Y)` → `MovieName (2024)`
   - TV Shows: `$S/Season $s/$s$e - $t` → `Show/Season 1/S01E01 - Episode Title`

4. **Rename & Clean:**
   - Move to: `/manual_staging/ready_to_upload`
   - Keep folder structure for TV shows
   - Generate `.nfo` files

5. **Export:**
   - Format: KODI NFO (standard for media servers)
   - Include: Metadata, artwork, ratings

### Alternatives to TMM

| Tool | Type | License | Pros | Cons |
| ------ | ------ | --------- | ------ | ------ |
| **tinyMediaManager** | Manager | OSS | Batch processing; multi-source metadata; NFO generation | UI not as polished; slower on large libraries |
| **Kodi** | Media Center | OSS | Excellent playback; metadata scraping; library management | Primarily playback-focused; less batch processing |
| **FileBot** | Renamer | Freeware (premium available) | Excellent file renaming; SceneAccess matching | Limited metadata scraping; requires scripting |
| **MediaElch** | Manager | OSS | Fast; good TV show support; clean UI | Less movie focus; community-driven |
| **Plex** | Media Server | Freemium | Excellent UI; automatic organization; remote access | Requires Plex server; limited customization |

**Recommendation:** Stick with **tinyMediaManager** for Media-ETL. It's specifically designed for batch video organization and has proven reliability with complex folder hierarchies.

---

## Setup & Integration

### Folder Structure for Workbench Tools

```text
/manual_staging/
├── audio_picard/              ← Picard reads from here
│   ├── Song1/
│   │   └── song1.mp3
│   └── Song2/
│       └── song2.flac
│
├── video_staging/             ← TMM reads from here
│   ├── Movie.2024/
│   │   ├── Movie.2024.mkv
│   │   ├── Movie.2024.nfo
│   │   └── poster.jpg
│   └── Show.S01E01/
│       ├── Show.S01E01.mkv
│       ├── Show.S01E01.nfo
│       └── Show.S01E01.srt
│
└── ready_to_upload/           ← Both tools write to here
    ├── Music/
    │   └── (organized by Picard)
    └── Videos/
        └── (organized by TMM)
```

### Picard Outbox Configuration

1. Open Picard → Options → Metadata
2. Set "Save to Outbox" destination: `/manual_staging/ready_to_upload`
3. Files saved will automatically be moved there after tagging

### TMM Export Configuration

1. Open TMM → Settings → Export
2. Set export path: `/manual_staging/ready_to_upload`
3. Enable "Move to export folder" option
4. Run "Rename & Clean" → files moved to ready_to_upload

---

## Workflow Comparison

### Audio Workflow (Picard)

```text
Beets confidence < threshold
         ↓
File → /manual_staging/audio_picard/
         ↓
User opens Picard
         ↓
Picard: Lookup → Verify → Save to Outbox
         ↓
/manual_staging/ready_to_upload/ (tagged & organized)
         ↓
Syncer: rclone move to NAS music library
```

### Video Workflow (TMM)

```text
All video files
         ↓
Sifter moves folder → /manual_staging/video_staging/
         ↓
User opens TMM
         ↓
TMM: Scan → Match metadata → Verify → Rename & Clean
         ↓
/manual_staging/ready_to_upload/ (organized with NFO)
         ↓
Syncer: rclone move to NAS media library
```

---

## Troubleshooting

### Picard

**Fingerprinting not working?**

- Requires AcoustID account (free): https://acoustid.org/
- Ensure network connectivity for MusicBrainz lookup

**Tags not writing?**

- Verify file format support (MP3, FLAC, OGG, M4A)
- Check file permissions in `/manual_staging/audio_picard/`

**Files not appearing in Outbox?**

- Verify Outbox path configured correctly
- Check "Save to Outbox" checkbox in Options

### TMM

**Metadata not matching?**

- Check metadata provider settings (TMDB, TVDB, IMDB)
- Try manual search if auto-match fails
- Verify file naming helps matching (e.g., `Show.Name.S01E01.mkv`)

**Files not organizing correctly?**

- Review file naming pattern in TMM settings
- Test on small batch before processing large library
- Check folder permissions in `/manual_staging/video_staging/`

**NFO files missing?**

- Enable NFO export in TMM settings
- Verify export path is `/manual_staging/ready_to_upload`
- Check "Create NFO" option in TMM preferences

---

## References

- **MusicBrainz Picard:** https://picard.musicbrainz.org/
- **tinyMediaManager:** https://www.tinymediamanager.org/
- **TMDB:** https://www.themoviedb.org/
- **TVDB:** https://www.thetvdb.com/
- **AcoustID:** https://acoustid.org/
