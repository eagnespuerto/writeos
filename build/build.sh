#!/bin/sh
# Builds the WriteOS ISO. Run this inside an Alpine Linux container or VM
# as root, from the repo root:
#
#   docker run --rm -v "$PWD":/src -w /src alpine:3.23 sh build/build.sh
#
# The finished ISO lands in ./out/.

set -e  # shebang flags are ignored when run as "sh build/build.sh"

ALPINE_BRANCH="${ALPINE_BRANCH:-v3.23}"
ARCH="${ARCH:-x86_64}"
MIRROR="${MIRROR:-https://dl-cdn.alpinelinux.org/alpine}"
SRC="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$SRC/out"

echo ">> Installing build tools"
apk add --no-cache alpine-sdk alpine-conf syslinux xorriso squashfs-tools \
	grub grub-efi mtools dosfstools git

echo ">> Preparing an unprivileged build user"
id build >/dev/null 2>&1 || adduser -D build
addgroup build abuild
su build -c "abuild-keygen -a -n"
cp /home/build/.abuild/*.rsa.pub /etc/apk/keys/

WORK=/home/build/work
rm -rf "$WORK"
mkdir -p "$WORK" "$OUT"

echo ">> Fetching Alpine's image scripts ($ALPINE_BRANCH)"
# GitHub mirror: gitlab.alpinelinux.org blocks CI clones (HTTP 418).
git clone --depth 1 --branch "${ALPINE_BRANCH#v}-stable" \
	https://github.com/alpinelinux/aports.git "$WORK/aports"
cp "$SRC/build/mkimg.writeos.sh" "$SRC/build/genapkovl-writeos.sh" \
	"$WORK/aports/scripts/"
chmod +x "$WORK/aports/scripts/genapkovl-writeos.sh"
cp -a "$SRC/overlay" "$WORK/overlay"
chown -R build:build "$WORK" "$OUT"

WRITEOS_PACKAGES="$(sed -e 's/#.*//' -e '/^[[:space:]]*$/d' \
	"$SRC/build/packages.txt" | tr '\n' ' ')"

echo ">> Building the ISO (this takes a few minutes)"
su build -c "cd $WORK/aports/scripts && \
	WRITEOS_PACKAGES='$WRITEOS_PACKAGES' WRITEOS_OVERLAY='$WORK/overlay' \
	sh mkimage.sh --tag '$ALPINE_BRANCH' --outdir '$OUT' --arch '$ARCH' \
	--workdir '$WORK/cache' \
	--repository '$MIRROR/$ALPINE_BRANCH/main' \
	--repository '$MIRROR/$ALPINE_BRANCH/community' \
	--profile writeos"

echo ">> Done:"
ls -lh "$OUT"/*.iso
