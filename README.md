kkkk
# DevOps Web Application Deployment

## Project Overview

This project demonstrates the deployment of a Python Flask web application on Ubuntu using DevOps practices.

The application uses Gunicorn as its application server and Nginx as a reverse proxy. Systemd manages the application process, while UFW provides firewall protection.

## Technology Stack

- Ubuntu 24.04
- Python and Flask
- Gunicorn
- Nginx
- systemd
- UFW
- Bash scripting
- Git and GitHub

## Architecture

Client → Nginx (Port 80) → Gunicorn (127.0.0.1:5000) → Flask Application

## Project Structure

```text
devops-project/
├── app/
│   ├── app.py
│   ├── requirements.txt
│   └── venv/ (ignored by Git)
├── config/
│   └── app.env.example
├── docs/
├── logs/
├── scripts/
│   ├── monitor.sh
│   └── setup.sh
├── .gitignore
└── README.md
```

## Application Endpoints

| Endpoint | Purpose |
|---|---|
| `/` | Application information |
| `/health` | Application health check |

## Environment Configuration

Application and monitoring settings are stored in environment variables.

The repository contains `config/app.env.example` as a configuration template.

Create the active configuration file:

```bash
cp config/app.env.example config/app.env
```

The active `config/app.env` file is excluded from Git to prevent committing local configuration.

Available settings include:

| Variable | Purpose | Default |
|---|---|---|
| `APP_NAME` | Application name | DevOps Web Application |
| `APP_MESSAGE` | Welcome message | Welcome to our DevOps project! |
| `APP_HOST` | Flask development host | 127.0.0.1 |
| `APP_PORT` | Flask development port | 5000 |
| `GUNICORN_WORKERS` | Gunicorn worker count | 3 |
| `GUNICORN_BIND` | Gunicorn listening address | 127.0.0.1:5000 |
| `HEALTH_URL` | Application health endpoint | http://127.0.0.1/health |
| `DISK_THRESHOLD` | Disk usage warning threshold | 80 |
| `MEMORY_THRESHOLD` | Memory usage warning threshold | 80 |
| `CPU_THRESHOLD` | CPU usage warning threshold | 80 |

The setup and monitoring scripts load the active environment configuration.

## Deployment

The application runs under a dedicated `devopsapp` system user.

Systemd manages Gunicorn, which listens on `127.0.0.1:5000`. Nginx accepts HTTP requests on port 80 and forwards them to Gunicorn.

Check application status:

```bash
sudo systemctl status devopsapp
```

Check Nginx:

```bash
sudo nginx -t
```

Test the application:

```bash
curl http://localhost/
curl http://localhost/health
```

## Monitoring

Run the monitoring script:

```bash
./scripts/monitor.sh
```

The monitoring system tracks disk, memory and CPU utilization while checking application health.

Results are recorded with timestamps in:

```text
logs/monitor.log
```

Warning thresholds are configurable through `config/app.env`.

## Automated Setup

The setup script automates:

- Required package installation.
- Project directory creation.
- Application service account creation.
- Python virtual environment setup.
- Environment configuration.
- File permissions.
- Systemd service configuration.
- Nginx reverse proxy configuration.
- Firewall configuration.

Run:

```bash
./scripts/setup.sh
```

The script requires a normal user with sudo privileges. It creates `config/app.env` from the example template if the active file does not exist. Existing configuration is preserved.

## Security

- Dedicated non-interactive application account.
- SSH public-key authentication.
- SSH password authentication disabled.
- Root SSH login disabled.
- UFW firewall enabled.
- Default incoming traffic denied.
- SSH, HTTP and HTTPS allowed by the configured firewall.
- Gunicorn bound to localhost.

## Troubleshooting

A deliberate failure test was performed by stopping the Gunicorn service.

**Problem:** Nginx returned `502 Bad Gateway`.

**Cause:** The backend application service was stopped.

**Resolution:**

```bash
sudo systemctl start devopsapp
```

**Verification:**

```bash
curl -i http://localhost/health
```

The service recovered and returned HTTP 200.

Further troubleshooting details are available in `docs/merge-conflict-resolution.md` for the Git conflict workflow.

## Project Status

The application deployment, networking, security configuration, monitoring and environment-based configuration have been implemented and tested in Ubuntu WSL2.

The setup script passes syntax validation. Testing on a separate fresh Ubuntu installation remains pending.
