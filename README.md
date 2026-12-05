# LFTP Premiumize Sync

A lightweight Alpine-based Docker container that automatically syncs files from Premiumize via SFTP at a configurable interval using `cron` and `lftp`.

## Features
- Runs automatically at a configurable interval (defaults to every 5 minutes).
- **Concurrency Protection**: Uses `flock` to ensure that if a previous sync is still running, the new scheduled run will exit immediately to prevent overlapping transfers.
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

| Variable | Description | Default |
| --- | --- | --- |
| `USERNAME` | Your Premiumize Customer ID / Username. | *Required* |
| `PASSWORD` | Your Premiumize PIN / Password. | *Required* |
| `REMOTE_BASE` | The remote directory path on Premiumize SFTP server to sync from. | *Required* |
| `CRON_INTERVAL` | The cron schedule expression for the sync job. | `*/5` (every 5 minutes) |

### Volumes

| Container Path | Description |
| --- | --- |
| `/mnt` | The local directory where synced files will be downloaded. |
