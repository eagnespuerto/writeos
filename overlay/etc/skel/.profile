# Start the WriteOS desktop when logging in on the first screen.
export PATH="/usr/local/bin:$PATH"
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
	exec startx
fi
