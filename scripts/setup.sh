
#!/bin/bash

# DevOps Project: Automated Ubuntu Setup
# Run with: ./scripts/setup.sh

set -Eeuo pipefail

# Identify project directory and invoking user
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CURRENT_USER="${SUDO_USER:-$USER}"
APP_DIR="$PROJECT_DIR/app"
CONFIG_DIR="$PROJECT_DIR/config"
ENV_FILE="$CONFIG_DIR/app.env"
ENV_TEMPLATE="$CONFIG_DIR/app.env.example"

APP_USER="devopsapp"
APP_GROUP="devopsapp"

SERVICE_FILE="/etc/systemd/system/devopsapp.service"
NGINX_CONFIG="/etc/nginx/sites-available/devopsapp"

echo "========================================"
echo " DevOps Project Automated Setup"
echo "========================================"

# Prevent execution directly as root
if [ "$EUID" -eq 0 ]; then
    echo "Run this script as a normal user with sudo privileges."
    exit 1
fi

if ! sudo -v; then
    echo "Sudo access is required."
    exit 1
fi

if [ ! -f "$APP_DIR/app.py" ] || [ ! -f "$APP_DIR/requirements.txt" ]; then
    echo "Error: app.py or requirements.txt is missing."
    exit 1
fi

echo "[1/8] Updating packages and installing dependencies..."

sudo apt-get update
sudo apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    nginx \
    openssh-server \
    curl \
    wget \
    git \
    ufw \
    dnsutils \
    acl \
    build-essential \
    tree

echo "[2/8] Creating project directories..."

mkdir -p "$PROJECT_DIR"/{app,config,docs,logs,scripts}

# Create active environment configuration if it does not exist.
if [ ! -f "$ENV_FILE" ]; then
    if [ -f "$ENV_TEMPLATE" ]; then
        cp "$ENV_TEMPLATE" "$ENV_FILE"
        echo "Created active configuration from template."
    else
        echo "ERROR: Environment template not found: $ENV_TEMPLATE"
        exit 1
    fi
else
    echo "Existing environment configuration preserved."
fi

# Load application configuration.
set -a
source "$ENV_FILE"
set +a

# Provide defaults for optional configuration values.
GUNICORN_WORKERS="${GUNICORN_WORKERS:-3}"
GUNICORN_BIND="${GUNICORN_BIND:-127.0.0.1:5000}"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1/health}"

echo "[3/8] Creating application service account..."

if ! id "$APP_USER" &>/dev/null; then
    sudo useradd --system \
        --user-group \
        --no-create-home \
        --shell /usr/sbin/nologin \
        "$APP_USER"
fi

echo "[4/8] Setting up Python environment..."

if [ ! -d "$APP_DIR/venv" ]; then
    python3 -m venv "$APP_DIR/venv"
fi

"$APP_DIR/venv/bin/pip" install --upgrade pip
"$APP_DIR/venv/bin/pip" install -r "$APP_DIR/requirements.txt"

echo "[5/8] Configuring project permissions..."

sudo chown -R "$CURRENT_USER:$APP_GROUP" "$PROJECT_DIR"

# Allow service account to traverse the user's home directory.
sudo setfacl -m "u:$APP_USER:--x" "$(dirname "$PROJECT_DIR")"

# Set permissions on project directories, excluding the virtual environment.
find "$PROJECT_DIR" \
    -path "$APP_DIR/venv" -prune -o \
    -type d -exec chmod 750 {} \;

# Set readable permissions on project files, excluding the virtual environment.
find "$PROJECT_DIR" \
    -path "$APP_DIR/venv" -prune -o \
    -type f -exec chmod 640 {} \;

# Restore executable permissions to project scripts.
chmod 750 "$PROJECT_DIR/scripts/"*.sh

# Allow the application service to read environment configuration.
sudo chown "$CURRENT_USER:$APP_GROUP" "$ENV_FILE"
chmod 640 "$ENV_FILE"

# Allow the application service to write monitoring logs.
sudo chown "$CURRENT_USER:$APP_GROUP" "$PROJECT_DIR/logs"
chmod 2770 "$PROJECT_DIR/logs"

echo "[6/8] Creating systemd service..."

sudo tee "$SERVICE_FILE" > /dev/null <<EOF
[Unit]
Description=DevOps Flask Application
After=network.target

[Service]
User=$APP_USER
Group=$APP_GROUP
WorkingDirectory=$APP_DIR
EnvironmentFile=$ENV_FILE
Environment="PATH=$APP_DIR/venv/bin"
ExecStart=$APP_DIR/venv/bin/gunicorn --no-control-socket --workers $GUNICORN_WORKERS --bind $GUNICORN_BIND app:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now devopsapp
sudo systemctl restart devopsapp

echo "[7/8] Configuring Nginx reverse proxy..."

sudo tee "$NGINX_CONFIG" > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://$GUNICORN_BIND;

        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF

sudo ln -sfn "$NGINX_CONFIG" /etc/nginx/sites-enabled/devopsapp
sudo rm -f /etc/nginx/sites-enabled/default

sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "[8/8] Configuring firewall..."

# Ensure SSH is available before enabling the firewall.
if systemctl list-unit-files ssh.socket | grep -q 'ssh.socket'; then
    sudo systemctl enable --now ssh.socket
else
    sudo systemctl enable --now ssh.service
fi

# Allow SSH, HTTP and HTTPS.
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx HTTP'
sudo ufw allow 'Nginx HTTPS'

# Set secure default policies.
sudo ufw default deny incoming
sudo ufw default allow outgoing

# Enable firewall.
sudo ufw --force enable

sudo ufw status verbose

echo "========================================"
echo " Setup completed."
echo "========================================"

echo "Application service:"
sudo systemctl is-active devopsapp

echo "Nginx service:"
sudo systemctl is-active nginx

echo "Application health:"
curl --fail --silent "$HEALTH_URL"
echo
