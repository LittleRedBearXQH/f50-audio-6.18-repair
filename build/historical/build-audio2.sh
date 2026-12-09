#!/bin/bash
set -euo pipefail
w=/vol1/1000/docker/temp/f50-audio-61854-20261208
cp -a --reflink=auto "$w/kernel/out-audio" "$w/kernel/out-audio2"
docker run --rm --name f50-audio2-build --network none --cpus 4 --memory 6g -v "$w:/job" f50-audio-61854-build:20261208 bash -c '
set -euo pipefail
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
K=/job/kernel/linux-6.18.54; O=/job/kernel/out-audio2
cd "$K"
scripts/config --file "$O/.config" --set-str LOCALVERSION "-f50audio2" --enable SND_DYNAMIC_MINORS --set-val SND_MAX_CARDS 32
make O="$O" olddefconfig
make O="$O" -j4 Image modules
'
echo AUDIO2_KERNEL_COMPLETE
