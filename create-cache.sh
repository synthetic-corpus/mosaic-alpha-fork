# This scripts downloads all videos.
# It uses the videos to to the tile cache files.
# Then uploads that same cahce to s3.

cd "$(dirname "$0")"
source ./set-values.sh

echo "Downloading from videos s3..." >> pipeline_status.log
$VENV_PYTHON -u tools/load_data_from_s3.py --videos > log_0_download.log 2>&1 || { echo "ERROR: could not download videos" >> log_0_download.log; exit 1; }

# 3. Preprocessing Steps (Sequential - Changed second to >> and fixed error strings)
echo "Running preprocess step 1 (splicer vids)..." >> pipeline_status.log
$VENV_PYTHON -u tools/splicer.py -video-folder /mnt/ebs/raw_vids -density 1 -out-dir /mnt/ebs/raw_photos > log_1_preprocess.log 2>&1 || { echo "ERROR: failed to splice videos" >> log_1_preprocess.log; exit 1; }

echo "Running preprocess step 2 (splicer photos)..." >> pipeline_status.log
$VENV_PYTHON -u tools/splicer.py -image-folder /mnt/ebs/raw_photos >> log_1_preprocess.log 2>&1 || { echo "ERROR: failed to process photos" >> log_1_preprocess.log; exit 1; }

# 4. Build the tile cache from /mnt/ebs/frames and upload it to s3.
echo "Building tile cache and uploading to s3..." >> pipeline_status.log
$VENV_PYTHON -u tools/create_cache.py > log_2_cache.log 2>&1 || { echo "ERROR: could not build or upload tile cache" >> log_2_cache.log; exit 1; }