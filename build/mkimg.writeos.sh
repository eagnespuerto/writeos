# mkimage profile for WriteOS. Copied into aports/scripts/ by build.sh.
# Based on Alpine's profile_standard (aports/scripts/mkimg.standard.sh).

profile_writeos() {
	profile_standard
	title="WriteOS"
	desc="A tiny, distraction-free writing computer."
	profile_abbrev="writeos"
	image_ext="iso"
	output_format="iso"
	hostname="writeos"
	apkovl="genapkovl-writeos.sh"

	# Boot messages also go to the serial port, so the CI boot test can
	# log them. The last console= (the screen) stays the main one.
	case "$ARCH" in
		x86*) kernel_cmdline="$kernel_cmdline console=ttyS0,115200 console=tty0" ;;
	esac

	# WRITEOS_PACKAGES is filled in by build.sh from build/packages.txt
	apks="$apks $WRITEOS_PACKAGES"
}
