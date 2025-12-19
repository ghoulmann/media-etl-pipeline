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

---

## 🛠️ Unified Access & Proxy Setup

This stack uses **Nginx Proxy Manager (NPM)** as a single entry point for all web tools. This allows you to access your pipeline via a single IP or domain.

### 🔑 First-Time Proxy Login

Many users are caught off guard by the default credentials. Use these for your initial login:

1. Navigate to `http://<your-server-ip>:81`.
2. **Default Username:** `admin@example.com`
3. **Default Password:** `changeme`
4. **Action Required:** You will be immediately prompted to update these credentials.

### 📊 Routing & Monitoring

Once logged in, create **Proxy Hosts** to route traffic to these internal container names:

* **slskd:** internal port `5030` (Music Search)
* **Dozzle:** internal port `8080` (Live Logs)
* **Portainer:** internal port `9443` (Container Management)

---

## 🏗️ System Architecture

### 1. The Confidence Gate (Automated)

The **Sifter** container monitors your `/complete` folder using `inotify-tools`.

* **High Confidence:** If `Beets` identifies a music match with high accuracy, it renames the file and moves it directly to the NAS.
* **Low Confidence:** If the match is uncertain, the Sifter moves the file to `manual_staging/audio_picard`.
* **Video:** All video files (MKV/MP4/AVI) are moved to `manual_staging/video_staging` with complete folder hierarchy and companion files (`.nfo`, `.srt`, `.jpg`, `.png`), ready for metadata scraping with tinyMediaManager.

### 2. The Workbench (Manual Processing)

For files that fail the automation gate, use these local tools on your host machine to process files sitting in your `manual_staging` directory:

* **MusicBrainz Picard (Audio):** Official open-source tagger for metadata lookup and correction. Process low-confidence audio files from `audio_picard`, verify MusicBrainz matches, save to `ready_to_upload`. See [docs/workbench/tools.md](docs/workbench/tools.md) for setup guide, installation, and alternative tools.
* **tinyMediaManager (Video):** Open-source media manager for TV shows and movies. Point to `video_staging`, scrape metadata from TMDB/TVDB/IMDB, organize with NFO files, export to `ready_to_upload`. See [docs/workbench/tools.md](docs/workbench/tools.md) for setup guide, open-source vs premium features, and alternative tools.

### 3. The Atomic Sync

The **Syncer** runs a CRON job (default: 3:00 AM daily). It uses a `--min-age 15m` rule to ensure it never touches a file you are currently saving in the Workbench. Once successfully moved to the NAS, it deletes the local copy to reclaim space.

---

## 📦 Setup & Installation

1. **Clone the Repo:**
```bash
git clone https://github.com/YOUR_USERNAME/media-etl.git
cd media-etl

```


2. **Configure:** `cp .env.example .env`
Update `.env` to match your local staging drive paths and NAS mount points.
3. **Deploy:**
```bash
docker compose up -d

```


4. **Gateway:** Log into the Proxy Gateway (**Port 81**) to set up your domain or internal access rules.

---

## 🤖 GitHub Actions & CI/CD

**When to Consult setup.md**

- **Before first deploy:** Follow [setup.md](setup.md) for prerequisites, copying `.env.example` to `.env`, and creating `rclone/rclone.conf` — these steps are required prior to `docker compose up -d`.
- **After deploy:** Use the web UIs (slskd, Nginx Proxy Manager, Portainer) for UI-driven configuration described in [setup.md](setup.md).

**Build & Download (Images)**

- **Pull from registry:** If you host images on Docker Hub/GHCR, run `docker compose pull` or `docker pull <registry>/<image>:<tag>` before starting the stack.
- **Build locally:** To build a service image locally (example: `sifter`):

```bash
docker build -t <yourhubuser>/media-etl/sifter:latest ./sifter
docker push <yourhubuser>/media-etl/sifter:latest
```

- **Notes:** Ensure `.env` is set (e.g. `GITHUB_USERNAME`) or update `docker-compose.yml` image references to point to your registry/tag.

**Portainer: Manage & Deploy**

- **Access:** Open `http://<host>:9443` to complete Portainer's first-time setup.
- **Deploy Stack:** Use Portainer → Stacks → "Add stack" → paste `docker-compose.yml` contents and deploy to manage the stack from the UI.
- **Operations:** Use Portainer to view container details, restart services, and attach consoles for troubleshooting.

**Nginx Proxy Manager: Entrypoint & Landing Page**

- **Architecture:** `docker-compose.yml` includes `jc21/nginx-proxy-manager` (container `media-gateway`) on the `proxy-tier` network, exposing ports `80`, `81`, and `443` on the host. All internal services (`slskd`, `dozzle`, `portainer`, `landing`) connect to this network with no exposed host ports — Nginx Proxy Manager is the single entrypoint for web access (see [docker-compose.yml](docker-compose.yml)).
- **Landing page included:** A lightweight `landing` service (nginx:alpine) is included, serving a simple dashboard at `landing:80` with links to slskd, dozzle, and portainer. Configure it as a Proxy Host in NPM to access via your domain root (see [setup.md](setup.md) for post-deploy steps).
- **HTTP by default:** Out of the box, all services run over HTTP (no TLS). For optional HTTPS/SSL:
  - Use NPM's UI to configure Let's Encrypt certificates (optional, after deployment).
  - Or manually add certificates if using a custom domain.
  - **Note:** TLS is NOT required for internal/LAN deployments.
- **Admin access:** Login to NPM admin UI at `http://<host>:81` using default credentials (then change immediately):
  - Username: `admin@example.com`
  - Password: `changeme`
  - **Security:** Restrict NPM admin UI (port 81) to localhost or use firewall rules if exposed to untrusted networks.
- **Recommended setup (see [setup.md](setup.md) for detailed steps):**
  - Create a Proxy Host for each service using hostname-based routing (e.g., `slskd.example.local` → `slskd:5030`).
  - Add a Proxy Host for your domain root pointing to the `landing:80` container for a cohesive dashboard.
  - Use strong admin credentials; disable the default credentials immediately after first login.

This repository is **Cloud-Native** ready:

* **Multi-Arch Builds:** Docker images are automatically built for `AMD64` and `ARM64` (Raspberry Pi/NAS) on every push to the `main` branch.
* **Auto-Releases:** Pushing a version tag (e.g., `v1.0.0`) triggers a formal GitHub Release that packages the configuration into a `.zip` for easy distribution.

---

## ⚙️ Customization

To adjust the "strictness" of the automation, edit `sifter/config.yaml`:

* **Strict Mode:** Set `strong_rec_only: yes`. Beets will only move files it is 100% sure about.
* **Relaxed Mode:** Set `strong_rec_only: no`. This allows more automated moves but may require occasional manual cleanup on the NAS.

---

## 📚 Documentation

- **[Quick Start](docs/setup/quickstart.md)** — Get running in 5 minutes
- **[Architecture](docs/architecture/overview.md)** — Understand how the pipeline works
- **[Troubleshooting](docs/troubleshooting/common-issues.md)** — Fix common problems
- **[Configuration](docs/configuration/env-vars.md)** — Detailed settings reference
- **Full docs:** [docs/](docs/) folder

## 🤝 Contributing

Found a way to automate ebook or photo sorting? Open a PR! We love expanding the Sifter logic to handle new media types.

