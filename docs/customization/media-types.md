# Adding Media Types

## Extending Sifter for Other Formats

The Sifter is designed to be extended. Current support:

- **Audio:** MP3, FLAC, OGG, M4A, WAV (via Beets + Chromaprint)
- **Video:** MKV, MP4 (routed to manual_staging/video_staging)
- **Ebooks:** Can be added (requires tool integration)
- **Photos:** Can be added (requires tool integration)

## Adding Ebook Support (Example)

### 1. Modify Sifter Script

Edit `sifter/sifter.sh` to detect ebook file types and route them:

```bash
if [[ "$filename" =~ \.(epub|pdf|mobi)$ ]]; then
    mkdir -p "$EBOOK_STAGING"
    mv "$filepath" "$EBOOK_STAGING"
    log "📕 Ebook routed to ebook_staging: $filename"
fi
```

### 2. Add .env Variables

```bash
EBOOK_STAGING=/manual_staging/ebook_staging
EBOOK_CONFIDENCE=0.85
```

### 3. Build & Redeploy

```bash
docker build -t <your-registry>/sifter:latest ./sifter
docker push <your-registry>/sifter:latest
docker compose pull sifter
docker compose up -d sifter
```

## Adding Custom Workflows

### Example: Auto-Organize by Genre

1. Extend Beets config to classify by genre
2. Modify move logic to use genre-based paths
3. Update documentation

See [Contributing](../reference/links.md) for submitting new features back to the project.

## Contributing New Media Types

If you've successfully added support for a new media type:

1. Update `sifter/sifter.sh`
2. Document configuration in `docs/customization/`
3. Open a PR with examples

We love expanding the pipeline's capabilities!
