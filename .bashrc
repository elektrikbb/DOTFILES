#!/bin/bash

# ALIASES

alias ls="eza"
alias find="find 2>/dev/null"
alias pacman="fpacman"
alias batper="cat /sys/class/power_supply/BAT0/capacity"
alias expose="python3 -m http.server 8989"
alias padoff="synclient TouchpadOff=$(synclient -l | grep -c 'TouchpadOff.*=.*0')"

# FUNCTIONS

addfilealias() {
    if [ "$#" -ne 2 ]; then
        echo "Usage: addfilealias <file_path> <alias_name>"
        return 1
    fi

    local file_path="$1"
    local alias_name="$2"
    local bashrc="$HOME/.bashrc"
    local marker="# APPS"

    if [ ! -e "$file_path" ]; then
        echo "Error: '$file_path' does not exist."
        return 1
    fi
    local full_path
    full_path=$(realpath "$file_path")

    if ! grep -Fxq "$marker" "$bashrc"; then
        echo "Error: Marker '$marker' not found in $bashrc."
        return 1
    fi

    local new_alias="alias ${alias_name}='\"${full_path}\"'"

    sed -i "\n/^${marker}$/a ${new_alias}" "$bashrc"

    source "$bashrc"
    echo "Added: $new_alias"
}

xxterm() {
	export XINIT_FLAG=1
	xinit "$HOME/.xinitrc" -- :0 vt1
}

xctwm() {
	export XINIT_FLAG=2
	xinit "$HOME/.xinitrc" -- :1 vt2
}

cbyobu() {
	export DISPLAY=:1
	exec byobu
}

dfscreen() {
	Dbuff="$DISPLAY"
	export DISPLAY="$1"

	redshift -x
	xrandr --output eDP1 --brightness $2
	redshift -O $3

	export DISPLAY="$Dbuff"
}

cbdefaults() {
	picom -b &
	flameshot &
	dunst &
	/usr/lib/xdg-desktop-portal-gtk &
	dfscreen :1 0.7 5000
}


fpacman() {
    command pacman "$@" || return $?

    local dir=/home/hira2/Backup/pacman
    local tmp

    mkdir -p "$dir" || return 1
    tmp=$(mktemp "$dir/packages.bak.XXXXXX") || return 1

    if command pacman -Qq > "$tmp"; then
        mv "$tmp" "$dir/packages.bak"
    else
        rm -f "$tmp"
        return 1
    fi
}

# APPS
alias pureref='"/home/hira2/Apps/PureRef/PureRef-2.1.4_x64.Appimage"'


alias minecraft="java -jar /home/hira2/Apps/Minecraft/Le*"
alias motrix="/home/hira2/Apps/Motrix/Mot*"
alias graphite="flatpak run art.graphite.Graphite"
alias drawio="/home/hira2/Apps/Drawio/draw*"

# EXPORT

export PATH=$PATH:/home/hira2/.local/bin
export XINIT_FALG=66

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# SLSsteam: Add wrapper to PATH
export PATH="$HOME/.local/share/SLSsteam/path:$PATH"

###############################################

if pgrep -x ctwm >/dev/null 2>&1; then
    export $(tr '\0' '\n' < /proc/$(pgrep -x ctwm | head -n 1)/environ | grep '^DBUS_SESSION_BUS_ADDRESS=')
fi

##############################################


