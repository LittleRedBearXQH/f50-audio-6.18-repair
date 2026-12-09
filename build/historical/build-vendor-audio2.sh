#!/bin/bash
set -euo pipefail
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
K=/job/kernel/linux-6.18.54 O=/job/kernel/out-audio2
B=/job/vendor-build-audio2
mkdir -p "$B" /job/artifacts-audio2/modules
extra=
for m in wcn_bsp sprd_wlan_combo sprdbt_tty sprd_modem sprd_pmic_wdt mali mu300_thermal ums9620_lpintc; do
 cp -a "/job/sources/kanoqwq/upstream/modules/$m" "$B/$m"
 [ -d "$B/wcn_bsp" ] || cp -a /job/sources/kanoqwq/upstream/modules/wcn_bsp "$B/wcn_bsp"
 [ -d "$B/sprd_modem" ] || cp -a /job/sources/kanoqwq/upstream/modules/sprd_modem "$B/sprd_modem"
 args=(); kcflags=
 if [ "$m" = mali ]; then
  cp -a "$B/sprd_modem/kinclude" "$B/mali/kinclude"
  kcflags="-I$B/mali/kinclude"
  args=("src=$B/mali" CONFIG_MALI_MIDGARD=m CONFIG_MALI_PLATFORM_NAME=qogirn6pro CONFIG_MALI_DEVFREQ=y CONFIG_DEVFREQ_THERMAL=y CONFIG_MALI_DEBUG=n CONFIG_MALI_FENCE_DEBUG=n BUILD=no)
 fi
 make -C "$O" M="$B/$m" KBUILD_EXTRA_SYMBOLS="$extra" KCFLAGS="$kcflags" "${args[@]}" -j4 modules > "/job/evidence/audio2-vendor-$m.log" 2>&1 || { tail -45 "/job/evidence/audio2-vendor-$m.log"; exit 1; }
 [ ! -f "$B/$m/Module.symvers" ] || extra="$extra $B/$m/Module.symvers"
 echo "VENDOR_COMPLETE $m"
done
cp -a /job/fixes/no-headset/sprd_audio "$B/sprd_audio"
cp "$K/drivers/dma/virt-dma.c" "$K/drivers/dma/virt-dma.h" "$K/drivers/dma/dmaengine.h" "$B/sprd_audio/dma/"
cp -a /job/sources/audio/kernel/common/audio_reserve "$B/audio_reserve"
for m in audio_reserve sprd_audio; do
 make -C "$O" M="$B/$m" KBUILD_EXTRA_SYMBOLS="$extra" -j4 modules > "/job/evidence/audio2-vendor-$m.log" 2>&1 || { tail -60 "/job/evidence/audio2-vendor-$m.log"; exit 1; }
 echo "AUDIO_COMPLETE $m"
done
find "$O" "$B" -name '*.ko' -exec cp '{}' /job/artifacts-audio2/modules/ \;
for p in /job/artifacts-audio2/modules/*.ko; do aarch64-linux-gnu-strip --strip-debug "$p"; done
cp "$O/arch/arm64/boot/Image" /job/artifacts-audio2/
cp "$O/.config" /job/artifacts-audio2/kernel.config
cp "$O/modules.builtin" "$O/modules.builtin.modinfo" /job/artifacts-audio2/
(cd /job/artifacts-audio2 && sha256sum Image kernel.config modules/*.ko > SHA256SUMS)
echo ALL_MODULES_COMPLETE
