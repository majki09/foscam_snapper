#!/bin/bash

DATE="`date +%Y%m%d_%H%M%S`"
OUTPUT_FILENAME=${DATE}

echo "Turning camera to ${PTZ_NAME}..."
curl -s "${FOSCAM_IP}:${PORT}/cgi-bin/CGIProxy.fcgi?cmd=ptzGotoPresetPoint&name=${PTZ_NAME}&usr=${USER}&pwd=${PASS}"
sleep 5
curl -s "${FOSCAM_IP}:${PORT}/cgi-bin/CGIProxy.fcgi?cmd=snapPicture2&usr=${USER}&pwd=${PASS}" -o $OUTPUT_DIR/$OUTPUT_FILENAME.jpg

echo "${OUTPUT_DIR}${OUTPUT_FILENAME}.jpg snapped"

if [[ ${UPLOAD_TO_PCLOUD} == "true" ]]; then
  echo "Uploading to pCloud: ${PCLOUD_OUTPUT_DIR}/${OUTPUT_FILENAME}"
  rclone copy ${OUTPUT_DIR} pCloud:${PCLOUD_OUTPUT_DIR}
  echo "Upload done"
fi
