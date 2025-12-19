# Post-Deployment Configuration

## Step 1: Verify Services

After `docker compose up -d`:

```bash
docker compose ps
```

All services should show `running` or `Up`.

## Step 2: Configure Nginx Proxy Manager

### 2a: First-Time Login

1. Open `http://<your-server-ip>:81` in your browser
2. Login with default credentials:
   - **Username:** `admin@example.com`
   - **Password:** `changeme`
3. You will be **immediately prompted to update these credentials**—choose a strong password

### 2b: Add Proxy Hosts

For each service, create a **Proxy Host** in NPM (Hosts → Proxy Hosts → Add Proxy Host):

| Hostname | Destination | Port | Purpose |
| --- | --- | --- | --- |
| `slskd.example.local` | `slskd` | `5030` | Music Search |
| `dozzle.example.local` | `dozzle` | `8080` | Container Logs |
| `portainer.example.local` | `portainer` | `9443` | Container Management |
| `docs.example.local` | `docs` | `80` | Documentation *(if `--profile docs` used)* |
| `home.example.local` | `landing-page` | `80` | Landing Dashboard |

**Example (slskd):**

1. NPM UI → Hosts → Proxy Hosts → Add Proxy Host
2. **Domain Names:** `slskd.example.local`
3. **Forward Hostname/IP:** `slskd`
4. **Forward Port:** `5030`
5. Save

### 2c: Optional HTTPS/SSL

To add SSL (not required for LAN):

1. Select a Proxy Host → SSL tab
2. **Request a new SSL Certificate** → **Let's Encrypt** (requires internet)
3. Or **Use Custom Certificate** if you have one

## Step 3: Configure Services

### slskd (Soulseek Downloads)

1. Open `http://slskd.example.local` (or via NPM landing page)
2. Login or create account
3. Set download paths:
   - **Incomplete:** `DATA_DIR/downloads/incomplete`
   - **Complete:** `DATA_DIR/downloads/complete`

See [slskd Configuration](../configuration/slskd.md) for detailed setup.

### Portainer (Container Management)

1. Open `http://portainer.example.local`
2. Complete first-time setup (admin user, password)
3. Connect to local Docker socket
4. Use for container/stack management, environment variable updates

See [Portainer Docs](https://docs.portainer.io/) for details.

### Dozzle (Live Logs)

1. Open `http://dozzle.example.local`
2. Read-only access to container logs in real-time
3. No configuration needed

## Step 4: Test the Pipeline

1. Download a music file via slskd (or manually place a test file in `/complete`)
2. Watch Dozzle logs for Sifter activity
3. Verify results in `manual_staging/` or NAS

## Step 5: Security Best Practices

- **Change NPM admin credentials immediately** after first login
- **Restrict port 81 (NPM admin)** to localhost or firewall if exposed to untrusted networks
- **Use HTTPS** if accessing from outside LAN
- **Update container images regularly:** `docker compose pull && docker compose up -d`

Next: [Configuration Reference](../configuration/env-vars.md)
