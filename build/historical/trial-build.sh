#!/bin/bash
set -euo pipefail
cd /job/kernel/linux-6.18.54
python3 /job/sources/kanoqwq/upstream/port/install.py .
for p in /job/sources/kanoqwq/upstream/patches/*.patch /job/sources/kanoqwq/upstream/patches/6.18/*.patch; do
 [ -e "$p" ] || continue
 if patch -p1 -N -s --dry-run < "$p" >/dev/null 2>&1; then patch -p1 -N -s < "$p"
 elif patch -p1 -R -s -f --dry-run < "$p" >/dev/null 2>&1; then :
 else echo "PATCH_FAILED: $p"; exit 1; fi
done
mkdir -p /job/kernel/out-original
cp /job/evidence/device.config /job/kernel/out-original/.config
make O=/job/kernel/out-original ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig
make O=/job/kernel/out-original ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j4 modules_prepare
mkdir -p /job/trial/sound/{soc,core,drivers}
cp /job/sources/audio/kernel/mainline/sound/Kbuild /job/trial/sound/
cp sound/soc/soc-*.c /job/trial/sound/soc/
cp sound/core/compress_offload.c /job/trial/sound/core/
cp sound/drivers/aloop.c sound/drivers/dummy.c /job/trial/sound/drivers/
make O=/job/kernel/out-original ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- M=/job/trial/sound -j4 modules
