# Deployment Documentation

## Application Deployment

The Flask application is deployed using Gunicorn and managed by systemd.

### Application Service

- Service name: `devopsapp`
- Service account: `devopsapp`
- Application directory: `~/devops-project/app`
- Gunicorn bind address: `127.0.0.1:5000`
- Worker processes: 3

### Useful Commands

Check application status:

```bash
sudo systemctl status devopsapp
```

Restart application:

```bash
sudo systemctl restart devopsapp
```

View application logs:

```bash
sudo journalctl -u devopsapp -n 30 --no-pager
```

### Nginx Configuration

Nginx listens on port 80 and forwards requests to Gunicorn on port 5000.

Validate Nginx configuration:

```bash
sudo nginx -t
```

Restart Nginx:

```bash
sudo systemctl restart nginx
```

### Health Verification

```bash
curl -i http://localhost/health
```

Expected HTTP response: `200 OK`.
