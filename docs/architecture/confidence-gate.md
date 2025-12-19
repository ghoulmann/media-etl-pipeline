# Confidence Gate

## How It Works

The **Confidence Gate** is the core intelligence of the Media-ETL pipeline. It decides whether a file should be:

1. **Auto-uploaded to NAS** (high confidence)
2. **Sent to manual review** (low confidence)

## Confidence Scoring

Beets uses multiple signals to assign a confidence score (0.0 to 1.0) to each match:

- **Metadata accuracy:** Artist, album, track name match
- **Album info:** Release year, label, catalog number match
- **Acoustic fingerprint match:** Chromaprint similarity to MusicBrainz reference
- **Existing library:** Whether album is already known
- **Format/codec compatibility:** File type and quality

## Threshold Configuration

The threshold is set via `BEETS_CONFIDENCE` environment variable in `.env`:

```bash
# Strict mode: only very confident matches
BEETS_CONFIDENCE=0.90

# Moderate: good balance
BEETS_CONFIDENCE=0.75

# Loose: high automation, more false positives
BEETS_CONFIDENCE=0.50
```

## Decision Flow

```
Score ≥ Threshold?
  ├─ YES (e.g., 0.92 ≥ 0.90)
  │  └─ High Confidence
  │     ├─ Rename file with correct metadata
  │     ├─ Tag ID3/Vorbis comments
  │     └─ Move immediately to NAS
  │
  └─ NO (e.g., 0.68 < 0.90)
     └─ Low Confidence
        ├─ Keep original filename
        ├─ Move to manual_staging/audio_picard
        └─ Wait for human review via Picard
```

## Recommendations

- **LAN/trusted storage (Home NAS):** Use 0.75–0.85 for faster automation
- **Public/production NAS:** Use 0.90+ to minimize false positives
- **Initial setup:** Start at 0.90, lower if too many files in Workbench

See [Customization: Confidence Thresholds](../customization/confidence.md) for adjustment instructions.
