#!/bin/bash
set -e

echo "🚀 Starting initialization script..."

# Update system packages
apt update
apt install -y git vim htop curl

# Clone the repository
cd /workspace
git clone https://github.com/jerstadgeirivar-gmail/download-models.git
cd download-models

# Install Python dependencies if requirements.txt exists
if [ -f requirements.txt ]; then
    pip install --upgrade pip
    pip install -r requirements.txt
fi

# Make the script executable
chmod +x download_models.py

echo "✅ Init complete! Repository cloned to /workspace/download-models"
