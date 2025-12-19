# Media-ETL Pipeline Setup Guide

## Prerequisites

- Docker & Docker Compose installed
- 1TB+ available storage
- NAS mounted on host (if using NAS storage)
- rclone configured

## Step 1: Clone & Configure

```bash
git clone https://github.com/YOUR_USERNAME/media-etl-pipeline.git
cd media-etl-pipeline
cp .env.example .env
```

## Step 2: Update .env

Edit `.env` with your values (required **before** `docker-compose up`):

- `DATA_DIR` - your storage location (local disk path for music library)
- `NAS_MUSIC_MOUNT` - your NAS mount point (if using network storage)
- `GITHUB_USERNAME` - your GitHub username (for image builds if needed)
- `RCLONE_*` - your rclone remote configuration (passed to rclone container)

## Step 3: Set Up Rclone

Configure rclone **before** starting the stack (required **before** `docker-compose up`):

```bash
cp rclone/rclone.conf.example rclone/rclone.conf
# Edit and add your credentials
```

See [rclone/rclone.conf.example](rclone/rclone.conf.example) for detailed parameter documentation and links to remote-specific setup guides.

**Documentation**: [Rclone Official Docs](https://rclone.org/)

## Step 3b: Create Soulseek Account (Optional, for slskd)

If you plan to use **slskd** for music downloads:

1. Create a free account at [slskd GitHub](https://github.com/slskd/slskd)
2. You will enter this username/password in the slskd web UI **after** deployment (see Step 5 below)

**No action required here** — just have credentials ready for later.

## Step 4: Start Services

```bash
docker-compose up -d
```

## Step 5: Verify

```bash
docker-compose ps
docker-compose logs -f
```

## Step 6: Configure Nginx Proxy Manager (Post-Deploy)

After `docker-compose up -d` completes, configure Nginx Proxy Manager (NPM) to route traffic to internal services:

### 6a: First-Time Login

1. Open `http://<your-server-ip>:81` in your browser.
2. Login with default credentials:
   - **Username:** `admin@example.com`
   - **Password:** `changeme`
3. You will be **immediately prompted to update these credentials**. Choose a strong password and change the admin email.

### 6b: Add Proxy Hosts (Hostname-Based Routing)

For each service, create a **Proxy Host** in the NPM UI (Hosts → Proxy Hosts → Add Proxy Host):

| Hostname | Destination IP | Port | Purpose |
| --- | --- | --- | --- |
| `slskd.example.local` (or your domain) | `slskd` | `5030` | Music Search |
| `dozzle.example.local` (or your domain) | `dozzle` | `8080` | Container Logs |
| `portainer.example.local` (or your domain) | `portainer` | `9443` | Container Management |
| `docs.example.local` (or your domain) | `docs` | `80` | Documentation *(if `--profile docs` used)* |
| `home.example.local` or your domain root | `landing-page` | `80` | Landing Dashboard |

**Example steps (for one service):**

1. In NPM UI: Hosts → Proxy Hosts → Add Proxy Host
2. **Domain Names:** Enter `slskd.example.local` (or your chosen domain)
3. **Forward Hostname/IP:** Enter `slskd`
4. **Forward Port:** Enter `5030`
5. **Cache Assets** and **Block Common Exploits:** Leave as default (recommended)
6. Save

### 6c: Optional HTTPS/SSL

To add SSL certificates (optional, not required for LAN/internal use):

1. In NPM UI: Hosts → Proxy Hosts → (select a host) → SSL
2. Choose **Request a new SSL Certificate** and select **Let's Encrypt** (requires internet access)
3. Or **Use a Custom SSL Certificate** if you have one
4. **Note:** HTTP will work fine without SSL for internal deployments

### 6d: Security - Restrict Admin UI Access

To prevent unauthorized access to the NPM admin panel (port 81):

- **Option 1 (Recommended for LAN):** Restrict port 81 to localhost only via firewall rules or Docker port binding.
- **Option 2:** Use a reverse proxy or VPN to gate access.
- **Option 3:** Change NPM admin password regularly and monitor access logs.

### 6e: Optional - Add Documentation Server

To include the self-hosted documentation (optional):

```bash
# Include docs when starting:
docker compose --profile docs up -d

# Add a Proxy Host for docs:
# - Domain Names: docs.example.local
# - Forward Hostname/IP: docs
# - Forward Port: 80
```

Documentation will then be accessible at `http://docs.example.local` (via NPM proxy).

To access docs without NPM proxy:

- Direct: `http://localhost:8000` (if docs service runs standalone)
- Via proxy: Configure Proxy Host as shown above (recommended)

**Note:** Documentation is built automatically via GitHub Actions on every push to main. The pre-built `docs/site/` is committed to git, so no build step is needed during deployment.

## Access Points

All services are accessible after `docker-compose up -d`:

| Service | URL | Purpose | Configurable | Config Location |
| --- | --- | --- | --- | --- |
| **slskd** | [localhost:5030](http://localhost:5030) | Music downloads (Soulseek) | Yes (UI-based) | After deployment |
| **Nginx PM** | [localhost:81](http://localhost:81) | Reverse proxy / router | Yes (UI-based) | After deployment |
| **Portainer** | [localhost:9443](http://localhost:9443) | Container management | Yes (UI-based) | After deployment |
| **Dozzle** | [localhost:8080](http://localhost:8080) | Container logs viewer | Minimal | Read-only UI |

### Configuration Timing

- **Before `docker-compose up -d`** (required):
  - `.env` file variables
  - `rclone/rclone.conf` credentials

- **After `docker-compose up -d`** (via web UI):
  - slskd settings (username, downloads paths, listening port, etc.) - [slskd Configuration Guide](slskd/CONFIGURATION.md)
  - Nginx PM proxy rules and SSL - [Nginx PM Docs](https://nginxproxymanager.com/)
  - Portainer container/stack management - [Portainer Docs](https://www.portainer.io/documentation/)

### Configurable Tool Documentation

- **rclone**: [Remote configuration](https://rclone.org/overview/) - Configure **before** deployment
- **slskd**: [Configuration Guide](slskd/CONFIGURATION.md) - Configure **after** deployment via web UI at `localhost:5030`
- **Nginx PM**: [Setup Guide](https://nginxproxymanager.com/guide/) - Configure **after** deployment via web UI
- **Portainer**: [Admin Guide](https://docs.portainer.io/admin/settings/) - Configure **after** deployment via web UI
- **Docker Compose**: [Reference](https://docs.docker.com/compose/compose-file/) - Update `docker-compose.yml` and redeploy

See README.md for detailed architecture explanation.
