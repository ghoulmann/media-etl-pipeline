# Confidence Thresholds

## Adjusting Beets Confidence

The `BEETS_CONFIDENCE` variable controls how strict the Sifter is when matching files.

### In .env

```bash
BEETS_CONFIDENCE=0.90
```

### After Deployment (Portainer)

1. Open Portainer at `http://portainer.example.local`
2. Stacks → media-etl (or your stack name)
3. Scroll to `sifter` container environment
4. Find `BEETS_CONFIDENCE` variable
5. Update value
6. Click "Redeploy"

## Score Interpretation

- **0.95–1.0:** Extremely strict; only exact matches; most files need review
- **0.85–0.90:** Strict; high-quality matches; recommended for important libraries
- **0.75–0.85:** Moderate; good automation; occasional mismatches
- **0.50–0.75:** Loose; aggressive automation; more manual cleanup needed
- **< 0.50:** Very loose; most files auto-process; risk of significant errors

## Recommendation

- **Initial setup:** Start at 0.90 and monitor results
- **After 1 week:** Adjust based on manual review volume
- **Home/trusted NAS:** 0.75–0.85 (faster, acceptable risk)
- **Production/critical:** 0.90+ (slower, high accuracy)

## Testing Adjustments

1. Change threshold
2. Restart Sifter: `docker compose restart sifter`
3. Download a test file
4. Monitor logs and staging folder
5. Fine-tune as needed

See [Confidence Gate](../architecture/confidence-gate.md) for more details.
