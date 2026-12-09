#!/bin/bash
set -euo pipefail
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
K=/job/kernel/linux-6.18.54
O=/job/kernel/out-audio
cd "$K"
mkdir -p "$O"
cp /job/evidence/device.config "$O/.config"
scripts/config --file "$O/.config" --set-str LOCALVERSION '-f50audio1' --disable LOCALVERSION_AUTO --enable SOUND --module SND --module SND_PCM --module SND_TIMER --module SND_SOC --module SND_SOC_SPRD --enable SND_SOC_COMPRESS --enable DMADEVICES --module SPRD_DMA --module SND_ALOOP --module SND_DUMMY
make O="$O" olddefconfig
cp "$O/.config" /job/evidence/candidate.config
diff -u /job/evidence/device.config "$O/.config" > /job/evidence/candidate-config.diff || [ "$?" = 1 ]
make O="$O" -j4 Image modules
printf 'KERNEL_CANDIDATE_COMPLETE\n'

bash /job/build-vendor.sh
