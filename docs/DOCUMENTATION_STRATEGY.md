# Documentation Improvement Opportunities

**Focus:** Enhanced user experience and contributor onboarding  
**Scope:** Documentation strategy, structure, and content gaps

---

## Current State Assessment

### Strengths

- ✓ Comprehensive README with architecture overview
- ✓ Setup guide with step-by-step instructions
- ✓ Environment variables documented
- ✓ Copilot instructions for AI-assisted development
- ✓ Multi-level documentation (quick start → detailed guides)

### Gaps Identified

| Gap | Current State | Impact | Priority |
| ----- | --------------- | -------- | ---------- |
| **Workbench Tools** | Mentioned in README, no setup guide | Users unclear on tool setup/config | High |
| **Video Handling** | Documented post-implementation | Would help if explained pre-deployment | High |
| **Testing Guide** | Test cases exist, no centralized guide | Hard to find, no CI/CD integration | Medium |
| **Troubleshooting Index** | Scattered across files | Users must search multiple docs | High |
| **Architecture Diagrams** | Text-only descriptions | Hard to visualize data flow | Medium |
| **Common Workflows** | No dedicated section | New users don't know best practices | Medium |
| **Roadmap/Future** | No central vision | Contributors don't know project direction | Medium |
| **Glossary** | Missing | Terminology inconsistency | Low |
| **Video Tutorial** | None | Appeal to visual learners | Low |

---

## Proposed Documentation Structure

### Current Structure

```text
docs/
├── architecture/         (How it works)
├── configuration/        (Setup & customization)
├── customization/        (Tuning behavior)
├── reference/            (Technical details)
├── setup/                (Installation)
├── troubleshooting/      (Problem solving)
└── site/                 (MkDocs build)
```

### Proposed Enhanced Structure

```text
docs/
├── architecture/         (How it works)
│   ├── overview.md
│   ├── confidence-gate.md
│   ├── data-flow.md
│   ├── video-handling.md
│   └── audio-handling.md (NEW)
│
├── workbench/            (NEW - Manual curation)
│   ├── tools.md          (Picard & TMM setup)
│   ├── audio-workflow.md (NEW - Picard guide)
│   └── video-workflow.md (NEW - TMM guide)
│
├── configuration/        (Setup & customization)
│   ├── env-vars.md
│   ├── beets.md
│   ├── rclone.md
│   ├── slskd.md
│   └── npm.md
│
├── customization/        (Tuning behavior)
│   ├── confidence.md
│   ├── media-types.md
│   ├── workflows.md
│   └── file-extensions.md (NEW)
│
├── setup/                (Installation)
│   ├── prerequisites.md
│   ├── quickstart.md
│   ├── post-deployment.md
│   └── migration.md       (NEW)
│
├── troubleshooting/      (Problem solving)
│   ├── common-issues.md
│   ├── logs.md
│   ├── performance.md
│   ├── index.md           (NEW - centralized guide)
│   └── faq.md             (NEW)
│
├── roadmap/              (NEW - Future direction)
│   ├── tmm-integration.md
│   ├── future-features.md
│   └── vision.md
│
├── reference/            (Technical details)
│   ├── architecture.md
│   ├── links.md
│   ├── specification.md
│   └── glossary.md       (NEW)
│
├── contributing/         (NEW - Contributor guide)
│   ├── overview.md
│   ├── architecture.md
│   ├── development.md
│   └── testing.md
│
└── site/                 (MkDocs build)
```

---

## High-Priority Improvements

### 1. Workbench Tools Documentation (HIGH)

**Current Gap:**

- Users know Picard & TMM exist but lack setup/config guidance
- No comparison of manual vs automated workflows

**Solution:**

- Create comprehensive [docs/workbench/tools.md](../workbench/tools.md) ✓ **DONE**
- Add [docs/workbench/audio-workflow.md](NEW):
  - Picard step-by-step guide
  - Common metadata correction scenarios
  - Keyboard shortcuts and tips

- Add [docs/workbench/video-workflow.md](NEW):
  - TMM step-by-step guide
  - Metadata provider selection
  - NFO format explanations

**Benefit:**

- Users confident in manual curation process
- Reduced support burden for setup questions

---

### 2. Centralized Troubleshooting Index (HIGH)

**Current Gap:**

- Troubleshooting steps scattered across multiple files
- No quick reference guide
- Hard to search systematically

**Solution:**
Create [docs/troubleshooting/index.md](NEW):

```markdown
# Troubleshooting Quick Reference

## By Symptom
- [Files not moving](common-issues.md#files-not-moving)
- [Low confidence scores](logs.md#beets-confidence-check)
- [TMM not matching metadata](#future)
- [Syncer not running](common-issues.md#syncer-not-running)

## By Component
- [Sifter Issues](sifter-issues.md) - File detection & routing
- [Beets Issues](beets-issues.md) - Audio metadata matching
- [tinyMediaManager Issues](tmm-issues.md) - Video organization
- [Rclone Issues](rclone-issues.md) - NAS syncing
- [Docker Issues](docker-issues.md) - Container problems

## By Error Message
- Search common error texts
- Link to resolution procedures

## Performance Tuning
- [Sifter Performance](performance.md#sifter)
- [Beets Performance](performance.md#beets)
- [Rclone Performance](performance.md#rclone)

## Logs & Diagnostics
- [How to collect logs](logs.md#collecting)
- [Interpreting log output](logs.md#interpreting)
- [Common log patterns](logs.md#patterns)
```

**Benefit:**

- Faster problem resolution
- Better user self-service
- Reduced support requests

---

### 3. Video Handling Architecture (HIGH)

**Current Gap:**

- Video handling improvements documented post-implementation
- New users don't understand folder hierarchy preservation upfront

**Solution:**
Update [docs/architecture/video-handling.md](../architecture/video-handling.md) ✓ **DONE**

- Already created with comprehensive workflow
- Reference from [setup/quickstart.md](../setup/quickstart.md)

**Benefit:**

- Users understand complete video workflow before deployment
- Clearer mental model of pipeline

---

### 4. Common Workflows Guide (MEDIUM)

**Current Gap:**

- No documented best practices
- Users don't know optimal configurations for different scenarios

**Solution:**
Create [docs/customization/workflows.md](NEW) - Already exists, update with:

```markdown
## Audio Library Setup
- Conservative (strict): 0.95 confidence
- Balanced (recommended): 0.80 confidence
- Aggressive (lenient): 0.60 confidence

## Video Library Organization
- Movies only: disable video_staging
- TV shows only: configure TMM for series
- Mixed library: both enabled, TMM handles classification

## NAS Integration
- Local storage: skip NAS setup
- SMB mount: rclone SMB examples
- S3 cloud: rclone S3 examples
- Synology: specific rclone config

## Performance Tuning
- Large library: beets_max_matches, rclone batch size
- Limited resources: reduce scanning frequency
- High bandwidth: optimize rclone rate limiting
```

**Benefit:**

- Users make informed configuration choices
- Reduced experimentation/trial-and-error

---

### 5. FAQ / Common Questions (MEDIUM)

**Current Gap:**

- Support questions answered ad-hoc, not documented
- Same questions likely asked repeatedly

**Solution:**
Create [docs/troubleshooting/faq.md](NEW):

```markdown
## Installation & Setup
- "Do I need all tools or can I skip some?"
- "What if I don't have a NAS?"
- "Can I run this on Raspberry Pi?"
- "How much disk space do I need?"

## Configuration
- "What's the difference between confidence thresholds?"
- "Should I use Beets or manual tagging?"
- "How do I point rclone to my NAS?"

## Troubleshooting
- "Files in /complete but Sifter isn't processing them"
- "Beets matching too strict/lenient"
- "TMM won't open my video files"
- "Syncer not moving files to NAS"

## Advanced
- "Can I customize file naming?"
- "How do I add new metadata sources?"
- "Can I integrate with Plex/Kodi?"

## Operational
- "How often should I manually process files?"
- "What maintenance is required?"
- "Can I back up the library?"
```

**Benefit:**

- Faster support responses (link to FAQ)
- Better user self-service
- Identify common friction points

---

## Medium-Priority Improvements

### 6. Architecture Diagrams & Visualizations (MEDIUM)

**Current Gap:**

- Text-based descriptions harder to visualize
- Complex data flows benefit from diagrams

**Solution:**
Add to docs using Mermaid diagrams (MkDocs supports natively):

```markdown
## Data Flow Diagram

```mermaid
graph TD
    A[slskd downloads] --> B[/downloads/complete]
    B --> C{Sifter detects}
    C -->|Video| D[/manual_staging/video_staging]
    C -->|Audio| E{Confidence check}
    E -->|High| F[/mnt/nas/music]
    E -->|Low| G[/manual_staging/audio_picard]
    D --> H[User: TMM curation]
    G --> I[User: Picard curation]
    H --> J[/manual_staging/ready_to_upload]
    I --> J
    J --> K[Syncer: rclone move]
    K --> L[/mnt/nas]
```

**Benefit:**

- Clearer understanding of architecture
- Better onboarding for visual learners
- Helpful for contributor discussions

---

### 7. Contributing Guide (MEDIUM)

**Current Gap:**

- No clear guidance for contributors
- Unclear how to extend/modify pipeline

**Solution:**
Create [docs/contributing/](NEW) directory:

- **overview.md:** Contributing philosophy, Code of Conduct
- **architecture.md:** System design, extension points
- **development.md:** Setting up dev environment, local testing
- **testing.md:** Test procedures, CI/CD integration
- **documentation.md:** Doc standards, style guide

**Benefit:**

- Lower barrier for contributors
- More consistent pull requests
- Clearer project vision

---

### 8. Glossary (LOW)

**Current Gap:**

- Terminology inconsistent across docs
- Abbreviations (TMM, NFO, Beets) not explained

**Solution:**
Create [docs/reference/glossary.md](NEW):

```markdown
## Common Terms

**Confidence Score:** Beets metadata match confidence (0.0-1.0). 
Values ≥ threshold auto-import to NAS.

**Companion Files:** Supporting files that move with media
- Audio: album art (.jpg), lyrics (.lrc)
- Video: metadata (.nfo), subtitles (.srt), artwork (.jpg)

**inotify:** Linux file system monitoring. Sifter uses to detect new downloads.

**Headless:** Software running without GUI (e.g., Docker containers).

**NFO:** Kodi metadata format. XML files containing movie/show info.

**Fingerprinting:** Acoustic identification of songs using audio characteristics.

**Confidence Gate:** Beets logic that routes high-confidence to NAS, 
low-confidence to manual staging.
```

**Benefit:**

- Consistent terminology
- New users understand jargon
- Reduced confusion in discussions

---

## Documentation Standards

### Style Guide

Create [docs/contributing/documentation.md](NEW):

```markdown
## Writing Standards

### Language
- Use second person ("you should", not "one should")
- Active voice ("Sifter detects files" not "Files are detected")
- Clear, concise sentences

### Structure
- H1: Page title (only one per doc)
- H2: Main sections
- H3: Subsections
- H4+: Avoid (reconsider structure)

### Code Examples
- Always include language marker (```bash, ```yaml, etc.)
- Include context/comment before complex examples
- Show expected output for verification

### Cross-References
- Link to related docs using relative paths
- Include link text (not bare URLs)
- Test links are not broken

### Technical Accuracy
- Verify all commands work
- Update when Docker images/APIs change
- Note version-specific behavior
```

---

## User-Facing Improvements

### Feedback Channels

**Current:** No systematic feedback collection

**Proposal:**

1. Add "Was this helpful?" button to docs (via MkDocs plugins)
2. Link GitHub issues for documentation improvements
3. Monthly documentation review based on support tickets

### Onboarding Checklist

Create [docs/setup/onboarding-checklist.md](NEW):

For new users to verify complete setup:

- [ ] `.env` configured correctly
- [ ] `rclone.conf` created with credentials
- [ ] NAS mount tested and working
- [ ] Docker containers running
- [ ] Sifter logs showing "monitoring" message
- [ ] Test file downloaded (manual): verify moved to staging
- [ ] Audio: Picard can access staging folder
- [ ] Video: TMM can access staging folder
- [ ] Manual curation test completed
- [ ] Syncer moved test file to NAS

---

## Contributor-Facing Improvements

### Development Environment Setup

Create [docs/contributing/development.md](NEW):

```markdown
## Setting Up Development Environment

### Prerequisites
- Docker & Docker Compose
- Git
- Text editor (VS Code recommended)
- Linux or macOS (Windows via WSL)

### Clone & Setup
```bash
git clone https://github.com/USERNAME/media-etl-pipeline
cd media-etl-pipeline
cp .env.example .env
# Edit .env with local paths
docker-compose up -d
```

### Running Tests

```bash
# Run sifter tests
docker-compose exec sifter pytest

# Run integration tests
./scripts/integration-tests.sh
```

### Code Standards

- Bash: ShellCheck compliance
- Documentation: Markdown validation
- Docker: Security scanning

---

## Implementation Roadmap

### Phase 1: High-Priority (Immediate)

- ✓ Workbench tools guide ([docs/workbench/tools.md](../workbench/tools.md)) - **DONE**
- ✓ Video handling architecture ([docs/architecture/video-handling.md](../architecture/video-handling.md)) - **DONE**
- [ ] Centralized troubleshooting index
- [ ] FAQ document

### Phase 2: Medium-Priority (Next Quarter)

- [ ] Audio handling architecture document
- [ ] Common workflows guide (update existing)
- [ ] Architecture diagrams (Mermaid)
- [ ] TMM integration roadmap - ✓ **DONE**

### Phase 3: Low-Priority (Later)

- [ ] Contributing guidelines
- [ ] Glossary
- [ ] Development environment setup
- [ ] Video tutorials (optional)

---

## Success Metrics

### User Documentation

- ✓ New users complete setup in <1 hour
- ✓ 80%+ of support questions answered by existing docs
- ✓ Doc site average read time > 2 minutes (engagement)
- ✓ <5% of issues are "how do I configure X?"

### Contributor Documentation

- ✓ New contributors understand architecture in <2 hours
- ✓ Pull requests follow code standards
- ✓ <3 rounds of feedback needed per PR
- ✓ Documentation updated with code changes

---

## References

### Documentation Tools

- **MkDocs:** <https://www.mkdocs.org/>
- **Mermaid Diagrams:** <https://mermaid.js.org/>
- **Material for MkDocs:** <https://squidfunk.github.io/mkdocs-material/>

### Best Practices

- **Google Tech Writing:** <https://developers.google.com/tech-writing>
- **Diataxis Framework:** <https://diataxis.fr/>

### Related Documentation

- [Current README](../../README.md)
- [Setup Guide](../setup/quickstart.md)
- [Workbench Tools](../workbench/tools.md) - **NEW**
- [Sifter Improvements](../reference/sifter-improvements.md)
- [TMM Integration Plan](./tmm-integration.md) - **NEW**

---

## Questions for Stakeholders

1. **Priority:** Which gaps are most urgent for your use case?
2. **Format:** Prefer written guides, video tutorials, or interactive tools?
3. **Audience:** More focus on user docs or contributor docs?
4. **Scope:** Should we expand to include Picard/TMM as sub-projects?
5. **Maintenance:** Who will maintain documentation going forward?

---

**Created:** 2024-12-19  
**Last Updated:** 2024-12-19  
**Next Review:** 2024-Q1
