# Dockerized Network Health Checker

A beginner-friendly Docker project: it packages a Python network health checker
and its `ping` utility into a reproducible container. Give it a YAML list of
hosts and TCP ports, and it reports DNS resolution, ping reachability, and port
status as JSON.

## Features

- YAML host configuration
- DNS resolution checks
- Cross-platform ping checks
- TCP connection checks
- Timestamped JSON reports
- Optional file logging
- Cron-ready exit codes
- Docker image with the app's Python and system dependencies

## Requirements

- Docker Desktop or Docker Engine to run the container (recommended)
- Python 3.9+ and `ping` to run the script directly without Docker

## Setup

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

Windows PowerShell:

```powershell
py -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

## Configure Hosts

Edit `hosts.yaml`:

```yaml
hosts:
  - host: google.com
    ports:
      - 80
      - 443
  - host: github.com
    ports:
      - 22
      - 443
```

## Run

Print JSON to the terminal:

```bash
python network_health_checker.py
```

Write a JSON report and append a log:

```bash
python network_health_checker.py \
  --config hosts.yaml \
  --output report.json \
  --log network-health.log
```

## Run with Docker

Docker packages the Python app and its system dependency (`ping`) into an image.
You need Docker Desktop or Docker Engine installed and running.

Build the image from the project directory (the `.` means “use this directory
as the build context”):

```bash
docker build -t docker-network-health-checker .
```

Run the image. The command is the default `CMD` from the Dockerfile, and the
container prints its JSON report before exiting:

```bash
docker run --rm docker-network-health-checker
```

Containers are temporary, so files written only inside one disappear when it
is removed. To keep a report on your computer, mount a local `reports` folder
into the container and pass the checker its container-side path.

macOS/Linux:

```bash
mkdir -p reports
docker run --rm -v "$(pwd)/reports:/reports" docker-network-health-checker \
  --output /reports/report.json --log /reports/network-health.log
```

Windows PowerShell:

```powershell
New-Item -ItemType Directory -Force reports
docker run --rm -v "${PWD}/reports:/reports" docker-network-health-checker `
  --output /reports/report.json --log /reports/network-health.log
```

The left side of `-v` is a folder on your computer; the right side is where
that same folder appears inside the container. You can also override the
image's default command by placing arguments after the image name, as above.

To rebuild after changing the app or dependencies, run the `docker build`
command again. Docker reuses unchanged build layers to make this faster.

The script returns exit code `0` when all hosts are healthy and `1` when one or more hosts are unhealthy. Configuration errors return `2`.

## Cron Scheduling

Run every 15 minutes and log output:

```cron
*/15 * * * * cd /opt/network-health-checker && /usr/bin/python3 network_health_checker.py --config hosts.yaml --output reports/$(date +\%Y-\%m-\%d-\%H-\%M).json --log network-health.log >> /var/log/network-health-cron.log 2>&1
```

The cron command uses `date` for unique report filenames. If you do not need per-run files, replace the output path with a fixed `report.json`.

## Example Report

```json
{
  "generated_at": "2026-11-19T14:55:08Z",
  "summary": {
    "hosts": 2,
    "healthy": 2,
    "unhealthy": 0
  },
  "hosts": [
    {
      "host": "github.com",
      "checked_at": "2026-11-19T14:55:08Z",
      "healthy": true,
      "dns": {
        "status": "resolved",
        "addresses": ["140.82.112.3"],
        "error": null
      },
      "ping": {
        "status": "reachable",
        "error": null,
        "output": "ping output"
      },
      "tcp_ports": [
        {
          "port": 443,
          "status": "open",
          "error": null
        }
      ]
    }
  ]
}
```
