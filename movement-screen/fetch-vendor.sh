#!/usr/bin/env bash
# Downloads the pose-tracking files the page loads from mp/ (not stored in git).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p mp/wasm vendor-tmp
(cd vendor-tmp && npm pack @mediapipe/tasks-vision@0.10.14 >/dev/null && tar xzf mediapipe-tasks-vision-0.10.14.tgz)
cp vendor-tmp/package/vision_bundle.mjs mp/
cp vendor-tmp/package/wasm/* mp/wasm/
# The .task model is served under a .wasm name because the host only serves standard web file types.
curl -fsSL -o mp/pose_full_model.wasm https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_full/float16/1/pose_landmarker_full.task
rm -rf vendor-tmp
echo "Done: mp/ is ready."
