# LFTP Premiumize Sync

A lightweight Alpine-based Docker container that automatically syncs files from Premiumize via SFTP every 5 minutes using `cron` and `lftp`.

## Features
- Runs automatically every 5 minutes.
- Uses `lftp` with segmented downloading (`pget`) for high-speed transfers.
- Deletes source files after successful transfer (optional, based on the mirror command).
- Fully configurable via environment variables.

## Getting Started

### 1. Build the Docker Image

Build the image locally from the root of the project:

```bash
docker build -t lftp-premiumize-sync .
```

### 2. Run the Docker Container

Run the container in the background using the following `docker run` command. Make sure to replace the placeholder values with your actual Premiumize credentials and paths:

```bash
docker run -d \
  --name lftp-sync \
  --restart unless-stopped \
  -e USERNAME="your_premiumize_customer_id" \
  -e PASSWORD="your_premiumize_pin_or_password" \
  -e REMOTE_BASE="/path/to/remote/folder" \
  -v /path/to/local/destination:/mnt \
  lftp-premiumize-sync
```

### Environment Variables

| Variable | Description |
| --- | --- |
| `USERNAME` | Your Premiumize Customer ID / Username. |
| `PASSWORD` | Your Premiumize PIN / Password. |
| `REMOTE_BASE` | The remote directory path on Premiumize SFTP server to sync from. |

### Volumes

| Container Path | Description |
| --- | --- |
| `/mnt` | The local directory where synced files will be downloaded. |
