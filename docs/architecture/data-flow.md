# Data Flow Diagrams

## Complete Pipeline Flow

```mermaid
graph TD
    A["Download Complete<br/>/downloads/complete"] -->|inotify trigger| B["Sifter Container<br/>Start Processing"]
    B -->|Chromaprint| C["Acoustic<br/>Fingerprint"]
    C -->|Beets Library| D{Confidence<br/>Check}
    
    D -->|≥ Threshold<br/>High Confidence| E["Rename Files<br/>with Metadata"]
    D -->|< Threshold<br/>Low Confidence| F["Move to<br/>manual_staging/audio_picard"]
    D -->|Video Detected| G["Move to<br/>manual_staging/video_staging"]
    
    E -->|Immediate| H["NAS Upload<br/>/mnt/nas/music"]
    F -->|User Review| I["MusicBrainz Picard"]
    G -->|User Review| J["tinyMediaManager"]
    
    I -->|Save/Export| K["ready_to_upload"]
    J -->|Rename/Clean| K
    
    K -->|Daily 3:00 AM| L["Rclone Sync<br/>--min-age 15m"]
    L -->|Atomic Move| H
    L -->|Delete Local| M["Reclaim Space"]
```

## Confidence Gate Detail

```mermaid
graph TD
    A["File Detected"] -->|Extract Features| B["Chromaprint Audio ID"]
    B -->|Query MusicBrainz| C["Candidate Matches"]
    C -->|Calculate Score| D{Score ≥<br/>BEETS_CONFIDENCE?}
    
    D -->|Yes| E["High Confidence"]
    E -->|Auto-tag| F["Move to NAS"]
    E -->|Log| G["✓ Auto-processed"]
    
    D -->|No| H["Low Confidence"]
    H -->|Keep Original| I["Move to Workbench"]
    H -->|Log| J["⚠️ Manual review needed"]
```

## Syncer Safety Protocol

```mermaid
sequenceDiagram
    participant User as User<br/>Editing File
    participant Outbox as ready_to_upload
    participant Rclone as Rclone Sync<br/>--min-age 15m
    participant NAS as NAS Storage
    
    User ->> Outbox: Save file @ 2:50 AM
    Note over Outbox: File age: 0 min
    Rclone ->>+ NAS: Wake up @ 3:00 AM
    Note over Rclone: Check file age
    Rclone ->> Outbox: File age = 10 min?
    Note over Rclone: Still < 15 min, SKIP
    Rclone ->> Outbox: Wait/retry
    User ->> Outbox: Finish editing @ 3:05 AM
    Note over Outbox: File age: 15 min
    Rclone ->> Outbox: File age ≥ 15 min?
    Rclone ->>+ NAS: YES - Move file
    Rclone ->> Outbox: Delete local copy
    Note over Rclone: ✓ Safe transfer complete
```

## Nginx Proxy Routing

```mermaid
graph LR
    subgraph internet["Internet / LAN"]
        client["Browser<br/>Client"]
    end
    
    subgraph host["Host Machine"]
        port80["Port 80"]
        port443["Port 443"]
        port81["Port 81"]
    end
    
    subgraph proxy["proxy-tier Network"]
        npm["Nginx Proxy Manager"]
        landing["landing-page:80"]
        slskd["slskd:5030"]
        dozzle["dozzle:8080"]
        portainer["portainer:9443"]
        docs["docs:80"]
    end
    
    client -->|HTTP/HTTPS| port80
    client -->|HTTP/HTTPS| port443
    client -->|Admin UI| port81
    port80 --> npm
    port443 --> npm
    port81 --> npm
    npm -->|slskd.example.com| slskd
    npm -->|dozzle.example.com| dozzle
    npm -->|portainer.example.com| portainer
    npm -->|example.com/| landing
    npm -->|docs.example.com| docs
    
    style npm fill:#f9f,stroke:#333,stroke-width:3px
    style proxy fill:#f0f0f0,stroke:#666
```
