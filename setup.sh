#!/bin/bash
set -e

# 1. System library that opencv-python (cv2) needs to load on EC2.
echo "Installing cv2 system dependencies..."
sudo dnf install -y mesa-libGL

# 2. Working directory the pipeline reads from and saves to.
# Directories need the execute bit for subdirectories to be created inside
# them, so this is 777 rather than 666.
echo "Creating /mnt/ebs..."
sudo mkdir -p /mnt/ebs
sudo chmod 777 /mnt/ebs

# 3. Python virtual environment and project dependencies.
cd "$(dirname "$0")"
echo "Creating .venv..."
python3 -m venv .venv
source .venv/bin/activate
echo "Installing Python requirements..."
python -m pip install -r requirements.txt
