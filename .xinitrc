#!/bin/sh

export XDG_SESSION_TYPE="x11"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export NO_AT_BRIDGE=1
export GTK_A11Y=none

[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"
setxkbmap us
xset r rate 500 40

if [ "$XINIT_FLAG" = "1" ]; then
  exec /usr/bin/xterm -geometry 192x56
fi

if [ "$XINIT_FLAG" = "2" ]; then
  exec dbus-run-session -- sh -c '
    dbus-update-activation-environment DISPLAY XAUTHORITY XDG_SESSION_TYPE GTK_A11Y NO_AT_BRIDGE
    /usr/lib/dconf-service &
    /usr/lib/gvfsd &
    exec "$(command -v ctwm)"
  '
fi
