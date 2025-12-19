# Architecture Overview

## System Philosophy

The Media-ETL pipeline is built on a **"Confidence-Gate"** principle: automating perfect matches while preserving human judgment for complex cases.

## Five-Stage Pipeline

```mermaid
graph LR
    A["🌐 Ingest<br/>(slskd)"] -->|Download Complete| B["🔍 Sifter<br/>(Beets + inotify)"]
    B -->|High Confidence| C["✅ Auto-Upload<br/>(NAS)"]
    B -->|Low Confidence| D["👤 Workbench<br/>(Picard/TMM)"]
    D -->|Manual Fix| E["📦 Outbox<br/>(ready_to_upload)"]
    E -->|Scheduled| F["☁️ Syncer<br/>(Rclone)"]
    F -->|--min-age 15m| C
    G["📊 Monitor<br/>(Dozzle/Portainer)"] -.->|Live Logs| B
    G -.->|Live Logs| F
```

### 1. Ingest Stage (Acquisition)

**Tool:** `slskd` (Soulseek client)  
**Function:** Centralized music search and download UI  
**Storage Pattern:** Separates `/incomplete` (active) and `/complete` (finished) to prevent Sifter race conditions

### 2. Sifter Stage (Automation & Triage)

**Tools:** `inotify-tools` + `Beets` + `Chromaprint`  
**Function:** Real-time file detection, acoustic fingerprinting, confidence-based routing

**The Fork in the Road:**
- **High Confidence (≥ threshold):** Renamed and auto-uploaded to NAS
- **Low Confidence (< threshold):** Moved to `manual_staging/audio_picard` for review
- **Video Files:** All video detected and routed to `manual_staging/video_staging`

### 3. Workbench Stage (Human-in-the-Loop)

**Tools:** `MusicBrainz Picard` (audio) + `tinyMediaManager` (video)  
**Function:** Metadata curation and finalization  
**Output:** Files exported to `ready_to_upload` (the "Outbox")

### 4. Syncer Stage (Offloading)

**Tool:** `Rclone` with Ofelia scheduler  
**Function:** Atomic, scheduled migration to NAS/cloud  
**Safety Features:**
- `--min-age 15m` prevents syncing files you're actively editing
- Deletes local copy upon successful transfer (space reclamation)
- CRON scheduled (default: 3:00 AM daily)

### 5. Monitor Stage (Visibility)

**Tools:** `Dozzle` + `Portainer`  
**Function:** Real-time logs and container orchestration

---

## Network Architecture

```mermaid
graph TB
    subgraph host["Host Machine"]
        port80["Port 80/443"]
        port81["Port 81<br/>(NPM Admin)"]
    end
    
    subgraph proxy["Proxy Tier Network"]
        npm["Nginx Proxy Manager<br/>(media-gateway)"]
        slskd["slskd:5030"]
        dozzle["Dozzle:8080"]
        portainer["Portainer:9443"]
        landing["Landing Page:80"]
        docs["Docs:80"]
        sifter["Sifter"]
        rclone["Rclone-Sync"]
    end
    
    port80 -->|routes via hostname| npm
    port81 -->|admin UI| npm
    npm -->|internal routing| slskd
    npm -->|internal routing| dozzle
    npm -->|internal routing| portainer
    npm -->|internal routing| landing
    npm -->|internal routing| docs
    npm -->|log access| sifter
    npm -->|log access| rclone
```

**Key principle:** Only Nginx Proxy Manager (port 80/81/443) is exposed on the host. All internal services remain on the `proxy-tier` network, accessible only through the proxy.

---

## Data Flow Summary

| Movement | Tool | Purpose | Condition |
|----------|------|---------|-----------|
| Web → Local | slskd | Initial Download | User-triggered |
| Local → NAS (Auto) | Beets | Instant Match | High confidence |
| Local → Workbench | Sifter Script | Uncertain Match | Low confidence |
| Workbench → Outbox | Picard/TMM | Metadata Fix | Manual save |
| Outbox → NAS (Final) | Rclone | Migration | Scheduled (3 AM) |

See [Data Flow Diagrams](data-flow.md) for detailed mermaid diagrams of each stage.
