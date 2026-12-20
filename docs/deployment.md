
# Deployment Documentation

## 1. Application Deployment

The Flask application is deployed on Ubuntu using Gunicorn as the WSGI application server. Systemd manages Gunicorn as a background service, while Nginx acts as a reverse proxy.

### Application Service Details

| Setting | Value |
|---|---|
| Service name | `devopsapp` |
| Service account | `devopsapp` |
| Application directory | `~/devops-project/app` |
| Gunicorn bind address | `127.0.0.1:5000` |
| Worker processes | 3 |
| Reverse proxy | Nginx |
| Public HTTP port | 80 |

## 2. Environment Configuration

Application and deployment settings are maintained in `config/app.env`.

The repository provides `config/app.env.example` as a template.

Create the active configuration:

```bash
cp config/app.env.example config/app.env
```

The active environment file is excluded from Git using `.gitignore`.

The configuration includes:

- Application name and welcome message.
- Flask development host and port.
- Gunicorn worker count and bind address.
- Application health-check URL.
- Disk, memory and CPU warning thresholds.

Systemd loads the configuration using the `EnvironmentFile` directive. The monitoring script also reads the same configuration file.

## 3. Systemd Service Management

The application runs under the dedicated non-login service account `devopsapp`.

Useful commands:

Check application status:

```bash
sudo systemctl status devopsapp
```

Restart application:

```bash
sudo systemctl restart devopsapp
```

Stop application:

```bash
sudo systemctl stop devopsapp
```

Start application:

```bash
sudo systemctl start devopsapp
```

Reload systemd after modifying its service configuration:

```bash
sudo systemctl daemon-reload
```

View application logs:

```bash
sudo journalctl -u devopsapp -n 30 --no-pager
```

## 4. Nginx Reverse Proxy Configuration

Nginx listens on port 80 and forwards incoming HTTP requests to the Gunicorn application server.

Request flow:

```text
Client → Nginx :80 → Gunicorn 127.0.0.1:5000 → Flask
```

Gunicorn listens on the local loopback interface, preventing direct external access to the application worker port.

Validate Nginx configuration:

```bash
sudo nginx -t
```

Restart Nginx:

```bash
sudo systemctl restart nginx
```

Check Nginx status:

```bash
sudo systemctl status nginx
```

## 5. Automated Setup

The project provides `scripts/setup.sh` to automate server preparation and application deployment.

Run:

```bash
./scripts/setup.sh
```

The script installs required packages, creates the service account, prepares the Python virtual environment, configures permissions, creates the systemd service, configures Nginx and applies firewall rules.

If `config/app.env` does not exist, the script creates it from `config/app.env.example`. Existing configuration is preserved.

The script requires a normal user with sudo privileges.

## 6. Health Verification

Test the application through Nginx:

```bash
curl -i http://localhost/
curl -i http://localhost/health
```

Expected health response:

```text
HTTP/1.1 200 OK
```

The `/health` endpoint returns JSON indicating that the application is healthy.

## 7. Monitoring

Run the monitoring script:

```bash
./scripts/monitor.sh
```

The script checks:

- Disk utilization.
- Memory utilization.
- CPU utilization.
- Application health through `/health`.

Results are recorded with timestamps in:

```text
logs/monitor.log
```

Warning thresholds are configurable through `config/app.env`.

## 8. Troubleshooting

A deliberate failure test was performed by stopping the application service.

**Problem:** Nginx returned `502 Bad Gateway`.

**Cause:** Gunicorn was unavailable because the systemd application service had been stopped.

**Resolution:**

```bash
sudo systemctl start devopsapp
```

**Verification:**

```bash
curl -i http://localhost/health
```

The application recovered and returned HTTP 200.

This test demonstrated how an unavailable backend affects reverse-proxy requests and how restarting the managed service restores application availability.

## 9. Validation Limitation

The application, systemd service, Nginx configuration and monitoring script were tested in the working Ubuntu WSL2 environment.

The setup script passed Bash syntax validation, but a complete deployment on a separate fresh Ubuntu installation has not yet been performed.
