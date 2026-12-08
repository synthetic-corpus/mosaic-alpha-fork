#!/bin/bash

cd "$(dirname "$0")"
source ./set-values.sh

echo "=== Starting Test Compare at $(date) ===" > pipeline_status.log

# 1. Create the shared mount and open it up.
echo "Creating /mnt/ebs..." >> pipeline_status.log
mkdir -p /mnt/ebs || { echo "ERROR: Failed to create directory /mnt/ebs" >> pipeline_status.log; exit 1; }
chmod 777 /mnt/ebs || { echo "ERROR: Failed to chmod 777 /mnt/ebs" >> pipeline_status.log; exit 1; }

# 2. Load the tile cache.
#echo "Downloading TILES_DATA from s3..." >> pipeline_status.log
#$VENV_PYTHON -u tools/load_data_from_s3.py --download-cache > log_1_cache.log 2>&1 || { echo "ERROR: could not download TILES_DATA" >> log_1_cache.log; exit 1; }

# 3. Load the sample photos.
#echo "Downloading sample photos from s3..." >> pipeline_status.log
#$VENV_PYTHON -u tools/load_data_from_s3.py --samples > log_1_samples.log 2>&1 || { echo "ERROR: could not download sample photos" >> log_1_samples.log; exit 1; }

# 4. Original legacy mosaic.
#echo "Running mosaic.py with suffix _legacyzero..." >> pipeline_status.log
#$VENV_PYTHON -u mosaicizers/mosaic.py -folder /mnt/ebs/samples -suffix _legacyzero > log_2_legacy.log 2>&1 || { echo "ERROR: could not run mosaic.py legacy" >> log_2_legacy.log; exit 1; }

# 5. v2 fitter, penalty 0.06 and k distance 1000, at 5x then 8x enlargement.
echo "Running mosaic-v2.py with penalty 0.06, k 1000, enlargement 5..." >> pipeline_status.log
$VENV_PYTHON -u mosaicizers/mosaic-v2.py -folder /mnt/ebs/samples -penalty 0.06 -kdistance 1000 -enlargement 5 -suffix _d1000_p6_e5_v2 > log_3_v2_e5.log 2>&1 || { echo "ERROR: could not run mosaic-v2.py e5" >> log_3_v2_e5.log; exit 1; }

echo "Running mosaic-v2.py with penalty 0.06, k 1000, enlargement 8..." >> pipeline_status.log
$VENV_PYTHON -u mosaicizers/mosaic-v2.py -folder /mnt/ebs/samples -penalty 0.06 -kdistance 1000 -enlargement 8 -suffix _d1000_p6_e8_v2 > log_3_v2_e8.log 2>&1 || { echo "ERROR: could not run mosaic-v2.py e8" >> log_3_v2_e8.log; exit 1; }


echo "Uploading results!" >> pipeline_status.log
$VENV_PYTHON -u tools/load_data_from_s3.py --upload-results > log_4_upload.log 2>&1 || { echo "ERROR: could not upload results " >> pipeline_status.log; exit 1; }
echo "=== Test Compare Finished Successfully at $(date) ===" >> pipeline_status.log
