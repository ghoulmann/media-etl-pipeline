# TMM Integration Plan: Automated Video Curation

**Status:** Future Enhancement  
**Priority:** Medium  
**Complexity:** High  
**Timeline:** Post-MVP  

---

## Problem Statement

### Current Workflow (Manual)

```mermaid
flowchart TD
    A["Video files detected by Sifter"] --> B["Moved to /manual_staging/video_staging/<br/>with companion files"]
    B --> C["🔋 User opens tinyMediaManager<br/>manually on host machine"]
    C --> D["TMM scans folder,<br/>matches metadata, downloads artwork"]
    D --> E["User clicks 'Rename & Clean'<br/>to organize files"]
    E --> F["Files moved to<br/>/manual_staging/ready_to_upload/"]
    F --> G["Syncer picks up and moves to NAS<br/>next scheduled run"]
    
    style C fill:#ffd700,stroke:#ff6b6b,stroke-width:3px
```

### Friction Points

1. **Manual Intervention Required:**
   - User must manually open TMM on host machine
   - Cannot be fully automated within the Docker stack
   - Blocks pipeline progress if user is unavailable

2. **UI-Driven Curation:**
   - All decisions made through TMM GUI
   - No headless/CLI automation possible with standard TMM
   - Difficult to batch process consistently

3. **Processing Delay:**
   - Video files sit in staging until user processes them
   - No automatic fallback if metadata matching is uncertain
   - Increases manual review overhead

4. **Documentation Complexity:**
   - Users must understand both Sifter AND TMM workflows
   - Installation/configuration of external tool creates friction
   - No clear integration point in the pipeline

---

## Proposed Solution: Containerized TMM with Automation

### Architecture

```mermaid
flowchart TD
    A["Video files detected by Sifter"] --> B["Moved to /manual_staging/video_staging/<br/>with companion files"]
    B --> C["🤖 TMM container monitors<br/>video_staging automatically"]
    C --> D["TMM CLI auto-scans,<br/>matches metadata, downloads artwork"]
    D --> E{"Confidence<br/>≥ 0.80?"}
    E -->|Yes| F["Rename & organize files"]
    E -->|No| G["Move to review queue<br/>for manual intervention"]
    F --> H["Moved to<br/>/manual_staging/ready_to_upload/"]
    H --> I["Syncer picks up and moves to NAS<br/>next scheduled run"]
    G --> J["User reviews & corrects<br/>metadata"]
    J --> H
    
    style C fill:#90ee90,stroke:#2d7a2d,stroke-width:2px
    style E fill:#87ceeb,stroke:#4169e1,stroke-width:2px
```

### Implementation Approach

#### **Phase 1: Containerize TMM**

Create a new service in `docker-compose.yml`:

```yaml
tmm:
  image: tinymediamanager/tmm:latest  # or custom image
  container_name: tmm-processor
  restart: unless-stopped
  volumes:
    - ${DATA_DIR}/manual_staging/video_staging:/watch
    - ${DATA_DIR}/manual_staging/ready_to_upload:/output
    - ${DATA_DIR}/tmm/config:/config
  environment:
    - TMM_HEADLESS=true
    - TMM_API_KEY=${TMM_API_KEY}  # Optional: for API access
  networks:
    - proxy-tier
  healthcheck:
    test: ["CMD", "curl", "-f", "http://localhost:5800"]  # Optional: if TMM exposes API
    interval: 60s
    timeout: 10s
    retries: 3
```

#### **Phase 2: CLI-Based Automation**

TMM supports command-line operations (headless mode):

```bash
# Scan for new files
tinyMediaManager.sh -update

# Rename and organize (automated)
tinyMediaManager.sh -rename

# Export metadata
tinyMediaManager.sh -export
```

Create a wrapper script that:

1. Monitors `/watch` for new files
2. Triggers TMM scan/match operations
3. Handles failures (retry logic, confidence thresholds)
4. Logs all operations for audit trail

#### **Phase 3: Confidence & Fallback Logic**

For videos TMM cannot confidently match:

```bash
# Confidence threshold config
TMM_MIN_CONFIDENCE=0.80  # 80% match confidence required

# Fallback behavior
if [ confidence < TMM_MIN_CONFIDENCE ]; then
    # Move to manual review queue
    mv $file /manual_staging/video_review_required/
    # Log for user notification
    log "⚠ Video requires manual review: low match confidence"
fi
```

#### **Phase 4: Integration with Scheduler**

Use Ofelia (already in stack) to trigger TMM operations:

```yaml
tmm:
  labels:
    ofelia.enabled: "true"
    ofelia.job-exec.scan: "docker exec tmm-processor /entrypoint.sh scan"
    ofelia.job-exec.rename: "docker exec tmm-processor /entrypoint.sh rename"
  # ... rest of config
```

Cron schedule (default: every 6 hours):

```text
OFELIA_SCHEDULE_TMM_SCAN="0 */6 * * *"      # Scan for new files
OFELIA_SCHEDULE_TMM_RENAME="30 */6 * * *"   # Organize after scan
```

---

## Implementation Details

### Custom Dockerfile

If using vanilla TMM image, create custom Dockerfile:

```dockerfile
FROM tinymediamanager/tmm:latest

# Add headless automation script
COPY scripts/tmm-automation.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Install utilities
RUN apt-get update && apt-get install -y \
    curl \
    jq \
    && rm -rf /var/lib/apt/lists/*

ENTRYPOINT ["/entrypoint.sh"]
```

### Automation Script (`scripts/tmm-automation.sh`)

```bash
#!/bin/bash
set -e

case "${1:-scan}" in
    scan)
        echo "Scanning /watch for new video files..."
        # Use TMM CLI to scan
        /tinyMediaManager.sh -update
        ;;
    
    rename)
        echo "Organizing and renaming files..."
        # Auto-organize matched files
        /tinyMediaManager.sh -rename \
            --min-confidence ${TMM_MIN_CONFIDENCE:-0.80}
        
        # Move low-confidence to review queue
        # Logic here...
        ;;
    
    export)
        echo "Exporting metadata..."
        /tinyMediaManager.sh -export
        ;;
    
    *)
        echo "Usage: $0 {scan|rename|export}"
        exit 1
        ;;
esac
```

### Configuration Files

Create `.env` variables for TMM:

```bash
# TMM Container Config
TMM_IMAGE=tinymediamanager/tmm:latest
TMM_MIN_CONFIDENCE=0.80          # Match confidence threshold
TMM_SCAN_SCHEDULE="0 */6 * * *"  # Every 6 hours
TMM_RENAME_SCHEDULE="30 */6 * * *"

# Metadata Providers (priority order)
TMM_PRIMARY_PROVIDER=TMDB        # The Movie Database
TMM_SECONDARY_PROVIDER=TVDB      # TV Episodic Database
TMM_FALLBACK_PROVIDER=IMDB       # IMDB

# Output Settings
TMM_NFO_FORMAT=KODI              # NFO metadata format
TMM_POSTER_SIZE=large            # Poster resolution
```

---

## Data Flow: Before vs After

### Before (Current - Manual)

```mermaid
flowchart TD
    A["Sifter: video detected"] --> B["video_staging/<br/>Show.S01E01.mkv<br/>Show.S01E01.nfo<br/>Show.S01E01.srt<br/>poster.jpg"]
    B --> C["⏸️ User must open TMM manually"] 
    C --> D["⏳ Waiting for user input"]
    D --> E["User clicks Scan → Match<br/>→ Rename & Clean"]
    E --> F["ready_to_upload/<br/>Show/Season 1/<br/>S01E01 - Title.mkv<br/>S01E01 - Title.nfo<br/>poster.jpg"]
    F --> G["Syncer runs<br/>daily at 3am"]
    G --> H["Files moved to NAS"]
    
    style C fill:#ff6b6b,stroke:#c92a2a,stroke-width:3px
    style D fill:#ffe0b2,stroke:#f57c00,stroke-width:2px
```

### After (Automated)

```mermaid
flowchart TD
    A["Sifter: video detected"] --> B["video_staging/<br/>Show.S01E01.mkv<br/>Show.S01E01.nfo<br/>Show.S01E01.srt<br/>poster.jpg"]
    B --> C["🤖 TMM container monitors<br/>runs every 6 hours"]
    C --> D["Scan: detects new files ✓"]
    D --> E["Match: queries TMDB/TVDB ✓"]
    E --> F{"Confidence<br/>≥ 0.80?"}
    F -->|YES| G["Download posters & artwork ✓<br/>Generate NFO files ✓<br/>Rename & organize ✓"]
    F -->|NO| H["Move to<br/>video_review_required/"]
    G --> I["ready_to_upload/<br/>Show/Season 1/<br/>S01E01 - Title.mkv<br/>S01E01 - Title.nfo<br/>poster.jpg"]
    H --> J["⏳ Awaiting manual review"]
    I --> K["Syncer runs<br/>daily at 3am"]
    K --> L["Files moved to NAS"]
    J --> M["User reviews & corrects"]
    M --> I
    
    style C fill:#90ee90,stroke:#2d7a2d,stroke-width:2px
    style F fill:#87ceeb,stroke:#4169e1,stroke-width:2px
    style G fill:#98fb98,stroke:#228b22,stroke-width:2px
```

---

## Benefits & Trade-Offs

### Benefits

| Aspect | Benefit |
| -------- | --------- |
| **Automation** | No manual TMM intervention needed for confident matches |
| **Speed** | Videos processed within 6 hours, not waiting for user |
| **Reliability** | Consistent metadata matching (no human variation) |
| **Scalability** | Can handle large batches without user bottleneck |
| **Simplicity** | Single unified stack; no external tool setup |
| **Observability** | Logs integration point like Sifter & Syncer |

### Trade-Offs

| Trade-Off | Mitigation |
| ----------- | ----------- |
| **Headless Complexity** | TMM CLI automation requires custom wrapper script |
| **Confidence Threshold** | May need tuning per library; fallback to review queue |
| **Resource Usage** | TMM container adds memory/CPU overhead |
| **Metadata Source Changes** | TMDB/TVDB API changes could break automation |
| **Low-Confidence Queue** | Still requires manual intervention (~10-15% of files) |

---

## Phase Timeline

```mermaid
gantt
    title TMM Integration Timeline (9-15 weeks)
    dateFormat YYYY-MM-DD
    section Phases
    Phase 1: POC :p1, 2024-12-20, 21d
    Phase 2: Implementation :p2, after p1, 42d
    Phase 3: Refinement :p3, after p2, 28d
    Phase 4: Release :p4, after p3, 14d
```

### Phase 1: POC (2-3 weeks)

- Research TMM headless capabilities
- Create basic Dockerfile
- Test CLI automation on sample data
- Document findings

### Phase 2: Implementation (4-6 weeks)

- Build automation wrapper scripts
- Integrate into docker-compose.yml
- Add Ofelia scheduling
- Extensive testing with real video library

### Phase 3: Refinement (2-4 weeks)

- Tune confidence thresholds
- Implement fallback/review queue
- Add error recovery logic
- Create operational documentation

### Phase 4: Release (1-2 weeks)

- Integration tests in CI/CD
- User documentation
- Migration guide (opt-in feature)

**Estimated Total:** 9-15 weeks for production-ready integration

---

## Risks & Mitigations

### Risk 1: TMM API/CLI Instability

**Impact:** Automation breaks when TMM updates  
**Mitigation:**

- Pin TMM version in Dockerfile
- Implement robust error handling and retries
- Maintain manual fallback workflow
- Monitor TMM release notes for breaking changes

### Risk 2: Poor Metadata Matching

**Impact:** Files organized incorrectly  
**Mitigation:**

- Implement strict confidence thresholds
- Route uncertain matches to review queue
- Add manual curation option for low-confidence files
- Allow per-file confidence override in config

### Risk 3: Processing Bottleneck

**Impact:** Large video batches exceed TMM capacity  
**Mitigation:**

- Add queue management (batch limits)
- Implement rate limiting for metadata API calls
- Monitor container performance
- Scale horizontally if needed (future)

### Risk 4: Dependency on External APIs

**Impact:** TMDB/TVDB API downtime breaks processing  
**Mitigation:**

- Implement retry logic with exponential backoff
- Cache previously matched metadata
- Allow offline mode with local database
- Fall back to manual review during API outages

---

## Documentation Strategy

### For Users

1. **Update README.md:**
   - Add optional TMM automation as "Advanced Setup"
   - Link to this roadmap document
   - Explain when to enable/disable feature

2. **Create docs/advanced/tmm-automation.md:**
   - Installation and configuration
   - Troubleshooting automation issues
   - Manual override procedures
   - Performance tuning

3. **Update docs/workbench/tools.md:**
   - Add section on containerized TMM
   - Compare manual vs automated workflows
   - Migration guide from manual to automated

### For Contributors

1. **Update CONTRIBUTING.md:**
   - Explain TMM integration architecture
   - Guide for testing automation
   - API/CLI documentation references
   - Known issues and workarounds

2. **Add docs/development/tmm-integration.md:**
   - Architecture diagrams
   - Code walkthrough for automation script
   - Testing procedures
   - Extension points for customization

3. **Create scripts/tmm-automation.sh:**
   - Well-commented code
   - Inline documentation
   - Examples of extending behavior

---

## Decision Framework

### When to Implement

Implement TMM integration when:

- ✓ Users report video curation is bottleneck
- ✓ Enough demand to justify development effort
- ✓ TMM community provides stable headless APIs
- ✓ Team has capacity for 10-15 week development

### When to Skip

Skip if:

- ✗ Users prefer manual control over automation
- ✗ TMM updates frequently (unstable API)
- ✗ Most videos require confidence < 80%
- ✗ Low user demand for this feature

---

## Success Criteria

### Phase 2 Success

- ✓ TMM container runs stable for 72+ hours
- ✓ Auto-scans detect 100% of new videos
- ✓ Metadata matching rate ≥85%
- ✓ No manual intervention for confident matches

### Phase 3 Success

- ✓ Fallback queue working for low-confidence files
- ✓ Error recovery prevents pipeline hangs
- ✓ Logs provide clear audit trail
- ✓ Documentation complete and tested

### Full Release Success

- ✓ Optional feature (backward compatible)
- ✓ User can enable/disable via `.env`
- ✓ Performance overhead <5% CPU, <200MB RAM
- ✓ User satisfaction with automation workflow

---

## Related Issues & Dependencies

### Related Improvements

- Sifter enhancements (folder hierarchy) - ✓ **COMPLETED**
- Video metadata preservation - ✓ **COMPLETED**
- Ofelia scheduler integration - ✓ **IN USE**

### Dependencies

- Docker Compose v1.29+ (for service dependencies)
- Ofelia scheduler (already in stack)
- TMDB/TVDB API access (requires account)

### Conflicts

- **Manual TMM workflow:** Both can coexist; users can choose
- **Other metadata tools:** Could integrate similar pattern (Picard, MediaElch)

---

## References

- **TMM Official:** <https://www.tinymediamanager.org/>
- **TMM GitHub:** <https://github.com/tinyMediaManager/tinyMediaManager>
- **TMM CLI Docs:** <https://www.tinymediamanager.org/help/cli-usage>
- **TMDB API:** <https://www.themoviedb.org/settings/api>
- **TVDB API:** <https://thetvdb.com/api-information>
- **Ofelia Docs:** <https://github.com/mcuadros/ofelia>
- **Current Workbench Guide:** [docs/workbench/tools.md](../workbench/tools.md)

---

## Implementation Checklist

- [ ] POC: Research TMM headless capabilities
- [ ] POC: Test CLI automation with sample videos
- [ ] Impl: Create custom Dockerfile
- [ ] Impl: Write automation wrapper script
- [ ] Impl: Add docker-compose service
- [ ] Impl: Integrate Ofelia scheduling
- [ ] Impl: Implement confidence thresholds
- [ ] Impl: Add fallback review queue
- [ ] Test: Unit tests for wrapper script
- [ ] Test: Integration tests with real videos
- [ ] Test: Performance testing (large batches)
- [ ] Docs: User documentation
- [ ] Docs: Developer documentation
- [ ] Docs: Migration guide
- [ ] Release: GitHub release notes
- [ ] Release: Update README roadmap

---

## Next Steps

1. **Evaluate Demand:** Gather user feedback on manual TMM workflow friction
2. **Research:** Deep dive into TMM CLI capabilities and stability
3. **Prototype:** Build POC to validate feasibility
4. **Decide:** Team decision on whether to pursue full implementation

**Owner:** [Assign contributor]  
**Last Updated:** 2024-12-19  
**Next Review:** 2024-Q2 (post-MVP release)
