# Nginx Proxy Manager

## Architecture

Nginx Proxy Manager (NPM) is the single entry point for all web-based services. It:

- Exposes ports 80, 443 (HTTP/HTTPS), and 81 (admin UI) on the host
- Routes traffic to internal services on the `proxy-tier` network
- Manages SSL/TLS certificates (optional)
- Provides a user-friendly UI for proxy configuration

## Accessing NPM

### Admin Panel

**URL:** `http://<host-ip>:81`

**Default Credentials:**
- Username: `admin@example.com`
- Password: `changeme`

⚠️ **Action Required:** Change credentials immediately after first login.

## Adding Proxy Hosts

### Hostname-Based Routing (Recommended)

1. **NPM UI:** Hosts → Proxy Hosts → Add Proxy Host
2. **Domain Names:** Enter your hostname (e.g., `slskd.example.local`)
3. **Forward Hostname/IP:** Container name (e.g., `slskd`)
4. **Forward Port:** Service port (e.g., `5030`)
5. **Cache Assets** and **Block Common Exploits:** Leave enabled
6. **Save**

### Example Configuration

| Hostname | Container | Port |
| --- | --- | --- |
| slskd.example.local | slskd | 5030 |
| dozzle.example.local | dozzle | 8080 |
| portainer.example.local | portainer | 9443 |
| docs.example.local | docs | 80 |
| example.local (root) | landing-page | 80 |

## HTTPS/SSL Configuration

### With Let's Encrypt (Automated)

1. **Select a Proxy Host** → SSL tab
2. **Request a new SSL Certificate**
3. **Let's Encrypt** (requires internet access and valid domain)
4. Accept terms and save

### With Custom Certificate

1. **Select a Proxy Host** → SSL tab
2. **Use Custom SSL Certificate**
3. Upload certificate + key files
4. Save

### Note

SSL/TLS is optional for LAN/internal deployments (HTTP is sufficient). Enable only if:
- Accessing from outside LAN
- Required by security policy
- Using public domain

## Security Recommendations

1. **Change admin credentials immediately** after first login
2. **Restrict port 81 access:**
   - Edit `docker-compose.yml` to bind port 81 to `127.0.0.1:81` (localhost only)
   - Or use firewall rules to restrict admin UI
3. **Use HTTPS** if exposing publicly
4. **Monitor access logs** regularly

## Troubleshooting

**Service not accessible via proxy:**
- Verify proxy host configuration (hostname, container name, port)
- Check container status: `docker compose ps`
- View NPM logs: `docker compose logs proxy`
- Verify container is on `proxy-tier` network

See [Common Issues](../troubleshooting/common-issues.md) for more help.
