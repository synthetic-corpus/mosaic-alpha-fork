#!/bin/bash
# Shared values for every pipeline script. Update this file on EC2.
# The other scripts load it automatically; you can also load it into
# your terminal with: source set-values.sh

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export S3_STORAGE="replace-with-bucket"
export VENV_PYTHON="$PROJECT_DIR/.venv/bin/python3"
