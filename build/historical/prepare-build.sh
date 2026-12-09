#!/bin/bash
set -euo pipefail
cd /vol1/1000/docker/temp/f50-audio-61854-20261208
export http_proxy=http://192.168.14.242:7897 https_proxy=http://192.168.14.242:7897
curl -fSL --retry 2 --max-time 600 https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.18.54.tar.xz -o downloads/linux-6.18.54.tar.xz
curl -fsSL --max-time 60 https://cdn.kernel.org/pub/linux/kernel/v6.x/sha256sums.asc -o downloads/kernel-sha256sums.asc
grep ' linux-6.18.54.tar.xz$' downloads/kernel-sha256sums.asc | (cd downloads && sha256sum -c -)
docker build --build-arg http_proxy="$http_proxy" --build-arg https_proxy="$https_proxy" -t f50-audio-61854-build:20261208 sources/kanoqwq/upstream
mkdir -p kernel
tar -xJf downloads/linux-6.18.54.tar.xz -C kernel
printf 'PREPARE_COMPLETE\n'
