#!/bin/bash
# Reconstruct the tested source/configuration recipe, without flashing a device.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
work=${F50_WORKDIR:-"$repo/work"}
mkdir -p "$work"/{sources,downloads,kernel,evidence,fixes,packaging/reference,release/f50audio2}
work=$(cd "$work" && pwd)

checkout() {
    local url=$1 commit=$2 dest=$3
    if [ ! -d "$dest/.git" ]; then
        [ ! -e "$dest" ] || { echo "Existing non-git source directory: $dest" >&2; exit 1; }
        git init -q "$dest"
        git -C "$dest" remote add origin "$url"
        git -C "$dest" fetch --depth 1 origin "$commit"
        git -C "$dest" checkout --detach FETCH_HEAD
    fi
    [ "$(git -C "$dest" rev-parse HEAD)" = "$commit" ] || exit 1
    [ -z "$(git -C "$dest" status --porcelain)" ] || { echo "Modified source: $dest" >&2; exit 1; }
}
fetch() {
    local url=$1 hash=$2 dest=$3
    if [ ! -f "$dest" ]; then
        curl -fL --retry 2 "$url" -o "$dest.partial"
        printf '%s  %s\n' "$hash" "$dest.partial" | sha256sum -c -
        mv "$dest.partial" "$dest"
    fi
    printf '%s  %s\n' "$hash" "$dest" | sha256sum -c -
}
checkout https://github.com/kanoqwq/mu300-linux.git 177081c6fbae08647e7e87a2b7bd6e8ee0792072 "$work/sources/kanoqwq"
checkout https://github.com/kai-wu-cortex/mu300-audio.git 53cbe6a7344b7fa175ff87a73630f05e5862f483 "$work/sources/audio"
fetch https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.18.54.tar.xz \
    9df30b02dd8102bbd0be52556288ef6889ddbe7f1ddb96fbf847d0becf3eacac "$work/downloads/linux-6.18.54.tar.xz"
fetch https://github.com/dikeckaan/mu300-linux/releases/download/v2026.12.07.1/mu300-kernel.tar.gz \
    4ef41ac89fa1618ceeb14b2eb38b010e731e30f9258237e34ee20cd8fb2cdc63 "$work/downloads/packaging-reference-kernel.tar.gz"
if [ ! -d "$work/kernel/linux-6.18.54" ]; then
    tar -xJf "$work/downloads/linux-6.18.54.tar.xz" -C "$work/kernel"
fi
tar -xzf "$work/downloads/packaging-reference-kernel.tar.gz" -C "$work/packaging/reference" ./busybox ./logdw
mkdir -p "$work/kernel/out-audio2"
cp "$repo/kernel/config-6.18.54-f50audio2" "$work/kernel/out-audio2/.config"
cp "$repo/build/historical/validate-package-audio2.py" "$work/validate-package-audio2.py"
docker build --build-arg http_proxy="${http_proxy:-}" --build-arg https_proxy="${https_proxy:-}" \
    -t f50-audio-repair-builder "$repo/build"
docker run --rm --network none --cpus 4 --memory 6g \
    -v "$work:/job" -v "$repo:/repair:ro" f50-audio-repair-builder bash /repair/build/in-container.sh
echo "Built (not installed): $work/release/f50audio2"
