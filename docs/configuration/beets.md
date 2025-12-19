# Beets Configuration

Beets is the audio fingerprinting and tagging engine powering the Sifter stage.

## Key Settings

### Confidence Threshold

See [Customization: Confidence](../customization/confidence.md) for detailed guidance.

```bash
BEETS_CONFIDENCE=0.90
```

### Library Database

```bash
BEETS_LIBRARY_PATH=manual_staging/beets_library.db
```

Stores metadata about all imported/processed music.

## Advanced Configuration

For detailed Beets configuration, see [Beets Documentation](https://beets.io/doc/reference/config/).

Common customizations:
- **Acousticbrainz plugin** — Enhanced metadata from acousticbrainz.org
- **Fetch Art** — Auto-download album artwork
- **MusicBrainz plugin** — Custom query settings

See [Troubleshooting: Common Issues](../troubleshooting/common-issues.md#beets-not-finding-matches) if experiencing accuracy issues.
