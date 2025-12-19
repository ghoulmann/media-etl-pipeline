# Architecture Details

## Complete System Diagram

```mermaid
graph TB
    subgraph user["User Interaction"]
        web["Web Browser"]
        picard["MusicBrainz Picard<br/>(Host Machine)"]
        tmm["tinyMediaManager<br/>(Host Machine)"]
    end
    
    subgraph host["Host System"]
        storage["Storage Drive<br/>(5TB staging)"]
        nas["NAS Mount<br/>(Network Storage)"]
    end
    
    subgraph "Docker Containers (proxy-tier network)"
        npm["Nginx Proxy Manager<br/>port 80/81/443"]
        slskd["slskd:5030"]
        sifter["sifter<br/>(Beets + inotify)"]
        ofelia["ofelia-scheduler<br/>(CRON)"]
        rclone["rclone-sync"]
        dozzle["dozzle:8080"]
        portainer["portainer:9443"]
        landing["landing:80"]
        docs["docs:80"]
    end
    
    web -->|Port 80/443| npm
    web -->|Port 81 Admin| npm
    npm -->|Route hostname| slskd
    npm -->|Route hostname| dozzle
    npm -->|Route hostname| portainer
    npm -->|Route hostname| landing
    npm -->|Route hostname| docs
    
    slskd -->|Write| storage
    sifter -->|Read/Write| storage
    picard -->|Read/Write| storage
    tmm -->|Read/Write| storage
    rclone -->|Read| storage
    
    sifter -->|High confidence| nas
    rclone -->|Scheduled move| nas
    
    ofelia -->|Trigger daily| rclone
    dozzle -->|Stream logs| sifter
    dozzle -->|Stream logs| rclone
    portainer -->|Manage| sifter
    portainer -->|Manage| rclone
```

## Service Dependencies

```mermaid
graph LR
    npm["Nginx Proxy Manager<br/>(Entry Point)"]
    
    npm -->|port 5030| slskd["slskd"]
    slskd -->|Write| storage["Storage"]
    
    storage -->|Watch| sifter["Sifter"]
    sifter -->|Read/Write| storage
    sifter -->|High confidence| nas["NAS"]
    sifter -->|Query| mb["MusicBrainz<br/>(External)"]
    
    storage -->|Read| rclone["Rclone-Sync"]
    rclone -->|Move| nas
    
    ofelia["Ofelia Scheduler"] -->|Trigger| rclone
    
    npm -->|port 8080| dozzle["Dozzle"]
    npm -->|port 9443| portainer["Portainer"]
    
    dozzle -->|Read logs| sifter
    dozzle -->|Read logs| rclone
    portainer -->|Docker socket| all["All containers"]
    
    npm -->|port 80| landing["Landing Page"]
    npm -->|port 80| docs["Documentation"]
```

## File State Diagram

```mermaid
stateDiagram-v2
    [*] --> Downloading: User downloads via slskd
    
    Downloading --> Complete: Download finishes
    
    Complete --> Fingerprinting: Sifter detects
    
    Fingerprinting --> ScoreCalc: Chromaprint + MusicBrainz
    
    ScoreCalc --> HighConf: Score ≥ Threshold
    ScoreCalc --> LowConf: Score < Threshold
    ScoreCalc --> Video: Video detected
    
    HighConf --> AutoTag: Tag metadata
    AutoTag --> NAS_Auto: Move to NAS<br/>(Immediate)
    
    LowConf --> AudioReview: Move to<br/>manual_staging/audio_picard
    AudioReview --> PicardReview: User opens Picard
    PicardReview --> AudioCured: User fixes & saves
    
    Video --> VideoReview: Move to<br/>manual_staging/video_staging
    VideoReview --> TmmReview: User opens TMM
    TmmReview --> VideoCured: User scrapes & cleans
    
    AudioCured --> Outbox: Export to ready_to_upload
    VideoCured --> Outbox
    
    Outbox --> SyncWait: Await scheduled sync
    SyncWait --> Sync: Daily 3:00 AM
    Sync --> MinAgeCheck: File age ≥ 15m?
    MinAgeCheck --> NAS_Sync: Move to NAS
    MinAgeCheck --> Skip: Age < 15m, retry
    Skip --> Sync
    
    NAS_Auto --> [*]
    NAS_Sync --> [*]
```

## Proxy Routing Matrix

| Hostname | Container | Port | Internal Access | External Access |
| --- | --- | --- | --- | --- |
| slskd.example.local | slskd | 5030 | http | Via Nginx (Port 80) |
| dozzle.example.local | dozzle | 8080 | http | Via Nginx (Port 80) |
| portainer.example.local | portainer | 9443 | https | Via Nginx (Port 443) |
| docs.example.local | docs | 80 | http | Via Nginx (Port 80) |
| example.local | landing-page | 80 | http | Via Nginx (Port 80) |
| \<admin-ip\>:81 | Nginx Admin | 81 | http | Direct (Port 81) |

All external traffic flows through Nginx Proxy Manager, which routes internally to services on the proxy-tier network.
