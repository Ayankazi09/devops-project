# DevOps Web Application Deployment

## Project Overview

This project demonstrates the deployment of a Python Flask web application on Ubuntu using DevOps practices.

The application uses Gunicorn as its application server and Nginx as a reverse proxy. Systemd manages the application process, and UFW provides firewall protection.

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

## Deployment

The application runs as a dedicated `devopsapp` system user.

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
curl http://localhost/health
```

## Monitoring

Run the monitoring script:

```bash
./scripts/monitor.sh
```

The monitoring system tracks disk, memory and CPU utilization while checking application health. Results are recorded in timestamped entries in `logs/monitor.log`.

## Automated Setup

The setup script automates package installation, directory creation, Python environment setup, systemd service configuration, Nginx configuration and firewall rules.

```bash
./scripts/setup.sh
```

It requires a normal user with sudo privileges.

## Security

- Dedicated non-interactive application account.
- SSH public-key authentication.
- SSH password authentication disabled.
- Root SSH login disabled.
- UFW firewall enabled.
- Default incoming traffic denied.
- Only SSH, HTTP and HTTPS allowed by the configured firewall.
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

## Project Status

The application deployment, networking, security configuration, monitoring and automation scripts have been implemented and tested in Ubuntu WSL2.

Testing on a fresh Ubuntu installation remains a separate validation task.
