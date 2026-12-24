#!/bin/bash

# Makes the menu entries and file associations of Chrome and VS Code start them
# through gem-gpu-app. The entries are copies in /usr/local/share, which comes
# first in XDG_DATA_DIRS, so package updates do not undo this.

set -euo pipefail

DEST=/usr/local/share/applications
PROGRAMS='/usr/bin/google-chrome-stable|/usr/share/code/code'

mkdir -p "$DEST"

mapfile -t entries < <(grep -lE "^Exec=($PROGRAMS)( |$)" /usr/share/applications/*.desktop)
if [ ${#entries[@]} -eq 0 ]; then
    echo "ERROR: no menu entry of Chrome or VS Code found" >&2
    exit 1
fi

for entry in "${entries[@]}"; do
    sed -E "s#^Exec=($PROGRAMS)( |$)#Exec=/usr/local/bin/gem-gpu-app \1\2#" "$entry" > "$DEST/${entry##*/}"
done

update-desktop-database "$DEST"
