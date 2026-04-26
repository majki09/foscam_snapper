# foscam_snapper

Dockerized picture snapper from Foscam PTZ cameras with optional pCloud upload support.

## Overview

**foscam_snapper** is a lightweight Docker container that automatically captures snapshots from Foscam PTZ (Pan-Tilt-Zoom) cameras on a scheduled basis. It supports moving the camera to predefined preset positions before capturing images and can optionally upload captured images to pCloud for cloud storage and backup.

## Features

- 🎥 **Automated Snapshots**: Captures images from Foscam PTZ cameras at configurable intervals
- 📍 **Preset Positioning**: Automatically moves camera to specified preset positions before capturing
- ☁️ **pCloud Integration**: Optional automatic upload of captured images to pCloud storage
- 🐳 **Docker-based**: Containerized for easy deployment and portability
- ⏱️ **Cron-based Scheduling**: Flexible scheduling using standard cron expressions
- 🌍 **Timezone Support**: Full timezone support for accurate timestamped filenames

## Quick Start

### 1. Build the Docker Image

```bash
docker build -t foscam_snapper:latest .
```

### 2. Configure Environment Variables

Create or update `compose.yaml` with your Foscam camera details:

```yaml
services:
    foscam_snapper:
        container_name: foscam_snapper
        image: foscam_snapper:latest
        volumes: 
            - /home/ubuntu/pictures:/root/output
        environment:
            - FOSCAM_IP=192.168.0.1
            - PORT=88
            - USER=foscam_user
            - PASS=foscam_pass
            - OUTPUT_DIR=/root/output
            - TZ=Europe/Warsaw
            - PTZ_NAME=scene01
            - UPLOAD_TO_PCLOUD=true
            - PCLOUD_OUTPUT_DIR=pictures
```

### 3. Configure pCloud (Optional)

If using pCloud upload, configure your pCloud token in `rclone.conf`:

```ini
[pCloud]
type = pcloud
hostname = eapi.pcloud.com
token = {"access_token":"YOUR_ACCESS_TOKEN_HERE","token_type":"bearer","expiry":"0001-01-01T00:00:00Z"}
```

To obtain your pCloud token, visit [pCloud](https://www.pcloud.com/) and configure rclone with your credentials.

### 4. Start the Container

```bash
docker-compose up -d
```

## Configuration

### Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `FOSCAM_IP` | IP address of your Foscam camera | `192.168.0.1` |
| `PORT` | Port number for Foscam camera | `88` |
| `USER` | Username for camera authentication | `admin` |
| `PASS` | Password for camera authentication | `password` |
| `OUTPUT_DIR` | Directory to store captured images | `/root/output` |
| `TZ` | Timezone for timestamps | `Europe/Warsaw` |
| `PTZ_NAME` | Preset position name to move camera to before capturing | `scene01` |
| `UPLOAD_TO_PCLOUD` | Enable/disable pCloud upload | `true` or `false` |
| `PCLOUD_OUTPUT_DIR` | pCloud directory for uploads | `pictures` |

### Scheduling

Capture frequency is controlled by the cron job in `snap.job`. By default:

- **Every minute**: Active (captures images every minute)
- **Every hour**: Commented out (can be enabled by uncommenting)

Edit `snap.job` to customize the schedule:

```bash
# Run every minute
* * * * * /bin/bash -c "/root/scripts/snap.sh" > /proc/1/fd/1 2> /proc/1/fd/2

# Run every hour (currently disabled)
# 0 * * * * /bin/bash -c "/root/scripts/snap.sh" > /proc/1/fd/1 2> /proc/1/fd/2
```

## Project Structure

```
.
├── Dockerfile              # Docker image definition
├── compose.yaml            # Docker Compose configuration
├── docker-entrypoint.sh    # Container startup script (handles timezone, cron)
├── snap.job                # Cron job schedule configuration
├── rclone.conf             # rclone configuration for pCloud
├── scripts/
│   └── snap.sh            # Main snapshot capture script
├── LICENSE                 # GPL-3.0 License
└── README.md              # This file
```

## How It Works

1. **Container Start**: Docker Compose starts the container and runs `docker-entrypoint.sh`
2. **Initialization**: Environment variables are exported, timezone is configured
3. **Cron Daemon**: The cron daemon starts and waits for scheduled events
4. **Scheduled Execution**: At each scheduled interval, `snap.sh` executes:
   - Moves camera to the preset position (`PTZ_NAME`)
   - Waits 5 seconds for camera movement to complete
   - Captures a snapshot with timestamp filename
   - (Optional) Uploads the image to pCloud if enabled
5. **Logging**: All output is sent to the container's stdout for Docker log viewing

## Dependencies

The Docker image includes:
- **curl**: For making HTTP requests to the camera API
- **cron**: For scheduling snapshot captures
- **rclone**: For cloud storage integration (pCloud)
- **tzdata**: For timezone support

## License

This project is licensed under the GNU General Public License v3.0 (GPL-3.0). See the [LICENSE](LICENSE) file for details.

## Troubleshooting

### Camera Not Responding
- Verify `FOSCAM_IP` and `PORT` are correct
- Ensure camera credentials (`USER`, `PASS`) are accurate
- Check network connectivity between container and camera

### Images Not Being Saved
- Verify `OUTPUT_DIR` volume is properly mounted and writable
- Check container logs: `docker logs foscam_snapper`
- Ensure sufficient disk space in the output directory

### pCloud Upload Not Working
- Verify `UPLOAD_TO_PCLOUD=true` is set
- Check rclone configuration in `rclone.conf` has valid token
- Ensure `PCLOUD_OUTPUT_DIR` exists in your pCloud account
- Check container logs for upload errors

### Viewing Logs
```bash
docker logs -f foscam_snapper
```

## Contributing

Pull requests are welcome! For major changes, please open an issue first to discuss proposed changes.
