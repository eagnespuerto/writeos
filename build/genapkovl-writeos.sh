#!/bin/sh -e
# Builds the WriteOS "apkovl": the settings layer that Alpine lays over
# the live system at boot. Based on aports/scripts/genapkovl-dhcp.sh.
# mkimage calls this with the hostname as $1 and expects
# "$1.apkovl.tar.gz" in the current directory.

HOSTNAME="$1"
if [ -z "$HOSTNAME" ]; then
	echo "usage: $0 hostname"
	exit 1
fi
: "${WRITEOS_OVERLAY:?set WRITEOS_OVERLAY to the overlay/ folder}"

cleanup() {
	rm -rf "$tmp"
}

makefile() {
	OWNER="$1"
	PERMS="$2"
	FILENAME="$3"
	cat > "$FILENAME"
	chown "$OWNER" "$FILENAME" 2>/dev/null || true
	chmod "$PERMS" "$FILENAME"
}

rc_add() {
	mkdir -p "$tmp"/etc/runlevels/"$2"
	ln -sf /etc/init.d/"$1" "$tmp"/etc/runlevels/"$2"/"$1"
}

tmp="$(mktemp -d)"
trap cleanup EXIT

# 1. Our own files (desktop theme, user skeleton, scripts)
cp -a "$WRITEOS_OVERLAY"/. "$tmp"/
chmod 0755 "$tmp"/usr/local/bin/* "$tmp"/etc/local.d/*.start
chmod 0400 "$tmp"/etc/doas.d/writeos.conf
chown -R 0:0 "$tmp" 2>/dev/null || true  # mkimage runs us under fakeroot

mkdir -p "$tmp"/etc
makefile root:root 0644 "$tmp"/etc/hostname <<EOF
$HOSTNAME
EOF

mkdir -p "$tmp"/etc/network
makefile root:root 0644 "$tmp"/etc/network/interfaces <<EOF
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet dhcp
EOF

# 2. Packages to install at boot (same list as the ISO)
mkdir -p "$tmp"/etc/apk
makefile root:root 0644 "$tmp"/etc/apk/world <<EOF
alpine-base
$(echo "$WRITEOS_PACKAGES" | tr ' ' '\n' | sed '/^$/d')
EOF

# 3. Services. udev replaces mdev so Xorg can see the keyboard and mouse.
rc_add devfs sysinit
rc_add dmesg sysinit
rc_add modloop sysinit   # kernel driver modules (keyboard, mouse, graphics)
rc_add udev sysinit
rc_add udev-trigger sysinit
rc_add udev-settle sysinit

rc_add hwclock boot
rc_add modules boot
rc_add sysctl boot
rc_add hostname boot
rc_add bootmisc boot
rc_add syslog boot
rc_add networking boot

rc_add udev-postmount default
rc_add dbus default
rc_add local default

rc_add mount-ro shutdown
rc_add killprocs shutdown
rc_add savecache shutdown

tar -c -C "$tmp" etc usr | gzip -9n > "$HOSTNAME".apkovl.tar.gz
