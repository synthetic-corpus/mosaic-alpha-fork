#!/bin/bash
# This script downloads the tile cache from s3 to /mnt/ebs.
# It assumes the cache has already been uploaded with create-cache.sh.

cd "$(dirname "$0")"
source ./set-values.sh

echo "Downloading tile cache from s3..." >> pipeline_status.log
$VENV_PYTHON -u tools/load_data_from_s3.py --download-cache > log_0_cache_download.log 2>&1 || { echo "ERROR: could not download tile cache" >> log_0_cache_download.log; exit 1; }
