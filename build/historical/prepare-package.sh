#!/bin/bash
set -euo pipefail
cd /vol1/1000/docker/temp/f50-audio-61854-20261208
export http_proxy=http://192.168.14.242:7897 https_proxy=http://192.168.14.242:7897
curl -fSL --retry 2 --max-time 600 https://github.com/dikeckaan/mu300-linux/releases/download/v2026.12.07.1/mu300-kernel.tar.gz -o downloads/packaging-reference-kernel.tar.gz
printf '4ef41ac89fa1618ceeb14b2eb38b010e731e30f9258237e34ee20cd8fb2cdc63  downloads/packaging-reference-kernel.tar.gz\n' | sha256sum -c -
mkdir -p packaging/reference release/f50audio1
tar -xzf downloads/packaging-reference-kernel.tar.gz -C packaging/reference ./busybox ./logdw
docker run --rm --name f50-audio-package --network none --cpus 2 --memory 2g -v "$PWD:/job" f50-audio-61854-build:20261208 bash /job/package-offline.sh
