#!/bin/bash
set -euo pipefail
cd /job
krel=6.18.54-f50audio2
src=/job/sources/kanoqwq
art=/job/artifacts-audio2
out=/job/release/f50audio2
payload=/job/packaging/payload-audio2
mkdir -p "$payload/modules"
(cd "$art" && sha256sum -c SHA256SUMS > /job/evidence/package-input-hashes.log)
python3 "$src/upstream/wrap-image.py" "$art/Image" "$payload/Image"
python3 "$src/boot/build-boot-image.py" --generic-ramdisk --modules "$art/modules" --module-order "$src/upstream/module-order.txt" --busybox /job/packaging/reference/busybox --logdw /job/packaging/reference/logdw --ueventd-perms "$src/android-vendor/ueventd-perms.sh" --out "$payload/ramdisk-generic.lz4"
cp "$art"/modules/*.ko "$payload/modules/"
cp "$art/kernel.config" "$art/modules.builtin" "$art/modules.builtin.modinfo" "$payload/"
printf '%s\n' "$krel" > "$payload/kernel.release"
printf 'f50\n' > "$payload/devices"
printf 'sdcard\nlinux-slot\ngpt-root\n' > "$payload/features"
find /job/kernel/out-audio2 -name '*.ko' -printf '%f\n' | LC_ALL=C sort > "$payload/modules.in-tree"
(cd "$payload" && sha256sum Image kernel.config > kernel.sha256 && sha256sum Image kernel.config modules/*.ko > modules.sha256)
python3 "$src/upstream/check-container-support.py" "$payload" > /job/evidence/package-container-support.log
python3 /job/validate-package-audio2.py
(cd "$payload" && tar --sort=name --owner=0 --group=0 --numeric-owner --mtime=@1796745600 -czf "$out/mu300-kernel-6.18.54-f50audio2-f50.tar.gz" .)
(cd "$out" && sha256sum mu300-kernel-6.18.54-f50audio2-f50.tar.gz > SHA256SUMS)
echo PACKAGE_COMPLETE
