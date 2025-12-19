# 🎵 Media-ETL: Automated Music & Video Pipeline

**From messy downloads to a curated, NAS-ready library with intelligent triage.**

This repository provides a multi-stage ETL (Extract, Transform, Load) pipeline for media. It is designed to take raw downloads and turn them into a structured library with minimal human intervention, using a **"Confidence-Gate"** system to separate perfect matches from files needing manual care.

## 🚀 The Data Life Cycle

| Stage | Purpose | Tool |
| --- | --- | --- |
| **1. Ingest** | Initial acquisition & file segregation. | `slskd` |
| **2. Sifter** | Real-time identification & auto-tagging. | `Beets` + `inotify` |
| **3. Workbench** | Human-in-the-loop quality control. | `Picard` / `TMM` |
| **4. Syncer** | Scheduled migration to NAS/Cloud. | `Rclone` |
| **5. Monitor** | Live logs and container orchestration. | `Dozzle` + `Portainer` |

## 🎯 Key Features

- **Confidence-Gate Intelligence:** High-confidence matches auto-upload to NAS; uncertain files await human review
- **Zero-Touch Automation:** inotify-based real-time file detection and routing
- **Cloud-Native:** Multi-arch Docker (AMD64, ARM64) with automated CI/CD builds
- **Single Entry Point:** Nginx Proxy Manager routes all web services via one IP/domain
- **Self-Contained:** All tools included; works offline on LAN

## 🚀 Quick Start

1. **Clone & Configure:**

   ```bash
   git clone https://github.com/YOUR_USERNAME/media-etl-pipeline.git
   cd media-etl-pipeline
   cp .env.example .env
   ```

2. **Update `.env`** — Set storage paths, NAS mount, GitHub username, rclone credentials

3. **Deploy:**

   ```bash
   docker compose up -d
   ```

4. **Access Services:** Open Nginx Proxy Manager at `http://<your-server-ip>:81` to configure routing

See [Setup](setup/quickstart.md) for detailed instructions.

## 📖 Documentation

- **[Architecture](architecture/overview.md)** — How each stage works and data flows through the pipeline
- **[Setup](setup/quickstart.md)** — Deploy and configure the system
- **[Configuration](configuration/env-vars.md)** — Detailed reference for all settings
- **[Troubleshooting](troubleshooting/common-issues.md)** — Common problems and solutions
- **[Customization](customization/confidence.md)** — Tune automation strictness and add features
- **[Reference](reference/specification.md)** — Technical specification and external links

## 🤖 GitHub Actions & CI/CD

This repository is **Cloud-Native** ready:

- **Multi-Arch Builds:** Docker images are automatically built for `AMD64` and `ARM64` (Raspberry Pi/NAS) on every push to the `main` branch
- **Auto-Releases:** Pushing a version tag (e.g., `v1.0.0`) triggers a formal GitHub Release with configuration `.zip`
- **Documentation:** Markdown docs auto-build and deploy to GitHub Pages on every push

## 🤝 Contributing

Found a way to automate ebook or photo sorting? Open a PR! We love expanding the Sifter logic to handle new media types.

## 📄 License

[Specify your license here]
