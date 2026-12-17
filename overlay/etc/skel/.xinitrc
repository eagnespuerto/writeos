#!/bin/sh
# WriteOS session: one window manager, nothing else running in the background.
# dbus-launch (package dbus-x11) gives apps a session bus; if it is ever
# missing, start the desktop anyway rather than dropping to a text screen.
if command -v dbus-launch >/dev/null 2>&1; then
	exec dbus-launch --exit-with-session openbox-session
fi
exec openbox-session
