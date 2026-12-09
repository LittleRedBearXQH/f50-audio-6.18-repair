#!/bin/bash
set -euo pipefail
r=6.18.54-f50audio2
mkdir -p /job/packaging/depmod-audio2/lib/modules/$r
cp /job/artifacts-audio2/modules/*.ko /job/packaging/depmod-audio2/lib/modules/$r/
cp /job/artifacts-audio2/modules.builtin* /job/packaging/depmod-audio2/lib/modules/$r/
find /job/packaging/depmod-audio2/lib/modules/$r -maxdepth 1 -name '*.ko' -printf '%f\n' | sort > /job/packaging/depmod-audio2/lib/modules/$r/modules.order
depmod -b /job/packaging/depmod-audio2 -e -F /job/kernel/out-audio2/System.map "$r" > /job/evidence/depmod-check.log 2>&1
if grep -E 'needs unknown symbol|disagrees about version|ERROR' /job/evidence/depmod-check.log; then exit 1; fi
cat /job/evidence/depmod-check.log
echo MODULE_DEPENDENCIES_PASS
