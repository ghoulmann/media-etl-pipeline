# Rclone Configuration

See [Rclone Official Docs](https://rclone.org/) for comprehensive setup.

## Basic Setup

### 1. Create rclone.conf

```bash
cp rclone/rclone.conf.example rclone/rclone.conf
```

### 2. Configure Remote (Example: NAS via SMB)

Edit `rclone/rclone.conf`:

```ini
[NAS_Music]
type = smb
host = 192.168.1.100
user = your_nas_user
pass = your_nas_password
domain = your_domain (if applicable)
```

### 3. Set Environment Variables

In `.env`:

```bash
RCLONE_CONFIG_PATH=rclone/rclone.conf
RCLONE_REMOTE_NAME=NAS_Music
RCLONE_SOURCE_PATH=/data
RCLONE_DEST_PATH=remote:NAS_Music
RCLONE_MIN_AGE=15m
```

## Supported Remote Types

- **SMB/CIFS** (NAS, Windows shares)
- **NFS** (Network File System)
- **S3** (AWS, Minio, etc.)
- **Google Drive, OneDrive, Dropbox**
- **FTP, SFTP**
- And many more (see [Rclone remotes](https://rclone.org/overview/))

## Testing Rclone Connection

```bash
# List remote contents
docker compose exec rclone-sync rclone ls NAS_Music

# Test move (dry-run)
docker compose exec rclone-sync rclone move /data NAS_Music --dry-run
```

## Security Notes

- Store credentials securely in `rclone.conf`
- Use service accounts or read-only credentials where possible
- Never commit `rclone.conf` to public repos (add to `.gitignore`)
- Consider encrypting credentials in production

See [Configuration: Environment Variables](env-vars.md) for full rclone config reference.
