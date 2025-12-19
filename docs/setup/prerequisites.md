# Prerequisites

## System Requirements

- **Docker & Docker Compose:** Latest versions recommended
- **Storage:** Minimum 1TB available on `DATA_DIR` (staging drive)
- **Network:** If using NAS, ensure network connectivity and mounting before deployment
- **Rclone:** Pre-configured credentials for your destination (NAS, cloud, etc.)

## Disk Space Allocation

Recommendation for 1TB staging drive:

- **500 GB:** Active downloads / staging area
- **300 GB:** Manual review buffer (Workbench)
- **200 GB:** Headroom for system operations

## Network Setup (NAS)

If using NAS storage:

1. Mount NAS on host before starting containers

   ```bash
   sudo mount -t nfs 192.168.1.100:/export/music /mnt/tnas/music
   ```

2. Ensure mount is persistent (add to `/etc/fstab`)

3. Verify permissions:

   ```bash
   touch /mnt/tnas/music/test.txt
   rm /mnt/tnas/music/test.txt
   ```

4. Set `NAS_MUSIC_MOUNT=/mnt/tnas/music` in `.env`

## GitHub Account (Optional, for CI/CD)

If using this repo with GitHub Actions to build Docker images:

- GitHub username (for GHCR image pulls)
- PAT (Personal Access Token) with `packages:read` scope if private images

## Soulseek Account (Optional, for slskd)

If using slskd for music downloads:

- Create free account at [Soulseek](https://www.slsknet.org/)
- You'll enter credentials in slskd web UI **after** deployment

See [slskd Configuration](../configuration/slskd.md) for post-deployment steps.
