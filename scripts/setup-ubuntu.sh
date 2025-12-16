#!/bin/bash
# ===========================================
# Ubuntu ARM64 Setup Script for n8n + Portainer
# ===========================================
# Run this script on a fresh Ubuntu ARM64 installation
# Usage: sudo ./scripts/setup-ubuntu.sh

set -e

echo "============================================"
echo "  N8N + Portainer Setup for Ubuntu ARM64"
echo "============================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root: sudo $0"
    exit 1
fi

# Update system
echo "[1/6] Updating system packages..."
apt update && apt upgrade -y

# Install dependencies
echo "[2/6] Installing dependencies..."
apt install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    software-properties-common

# Install Docker
echo "[3/6] Installing Docker..."
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh

    # Add current user to docker group
    usermod -aG docker $SUDO_USER
else
    echo "Docker is already installed"
fi

# Start and enable Docker
systemctl start docker
systemctl enable docker

# Install Docker Compose
echo "[4/6] Installing Docker Compose..."
if ! command -v docker-compose &> /dev/null; then
    apt install -y docker-compose-plugin
fi

# Install Portainer
echo "[5/6] Installing Portainer..."
if ! docker ps -a --format '{{.Names}}' | grep -q '^portainer$'; then
    docker volume create portainer_data
    docker run -d \
        -p 8000:8000 \
        -p 9443:9443 \
        --name portainer \
        --restart=always \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v portainer_data:/data \
        portainer/portainer-ce:latest
    echo "Portainer installed successfully!"
else
    echo "Portainer is already installed"
fi

# Configure firewall
echo "[6/6] Configuring firewall..."
if command -v ufw &> /dev/null; then
    ufw allow 22/tcp    # SSH
    ufw allow 5678/tcp  # n8n
    ufw allow 9443/tcp  # Portainer HTTPS
    ufw allow 8000/tcp  # Portainer Edge
    echo "Firewall rules added (UFW)"
fi

# Get server IP
SERVER_IP=$(hostname -I | awk '{print $1}')

echo ""
echo "============================================"
echo "  Setup Complete!"
echo "============================================"
echo ""
echo "Portainer URL: https://${SERVER_IP}:9443"
echo ""
echo "Next steps:"
echo "1. Access Portainer and create admin account"
echo "2. Copy .env.example to .env and configure"
echo "3. Deploy n8n stack via Portainer or docker-compose"
echo ""
echo "To deploy with docker-compose:"
echo "  cd /path/to/n8n-ubuntu-arm64"
echo "  cp .env.example .env"
echo "  nano .env  # Edit configuration"
echo "  docker compose up -d"
echo ""
echo "N8N will be available at: http://${SERVER_IP}:5678"
echo ""
echo "NOTE: Log out and log back in for docker group changes to take effect"
