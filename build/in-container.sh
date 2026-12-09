#!/bin/bash
set -euo pipefail
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
K=/job/kernel/linux-6.18.54
O=/job/kernel/out-audio2
cd "$K"
python3 /job/sources/kanoqwq/upstream/port/install.py .
for p in /job/sources/kanoqwq/upstream/patches/*.patch /job/sources/kanoqwq/upstream/patches/6.18/*.patch; do
    [ -f "$p" ] || continue
    if patch -p1 -N -s --dry-run < "$p" >/dev/null 2>&1; then patch -p1 -N -s < "$p"
    elif patch -p1 -R -s -f --dry-run < "$p" >/dev/null 2>&1; then :
    else echo "Cannot apply patch: $p" >&2; exit 1; fi
done
make O="$O" olddefconfig
make O="$O" -j4 Image modules

if [ ! -d /job/fixes/no-headset/sprd_audio ]; then
    mkdir -p /job/fixes/no-headset
    cp -a /job/sources/audio/kernel/mainline/sprd_audio /job/fixes/no-headset/sprd_audio
    patch -d /job/fixes/no-headset/sprd_audio -p1 < /repair/patches/0001-codec-optional-skip-headset.patch
fi
# These build/package stages use /job paths, not the historical NAS host paths.
# They copy source into build directories; use a fresh work directory for a fresh build.
bash /repair/build/historical/build-vendor-audio2.sh
bash /repair/build/historical/package-audio2.sh
