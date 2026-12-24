#!/bin/bash

set -euo pipefail

WORKDIR="$1"
ROOTDIR="$2"

"$WORKDIR/src/gemstone-firmware/copy-firmware.sh" "$ROOTDIR/lib/firmware"

# Not 'cp -a': it would also hand /usr/bin, /usr/lib and /usr/share to the user
# who ran the build, and that UID belongs to the first account added on the board.
UMLIBS="$WORKDIR/src/ti-img-rogue-umlibs/targetfs/j722s_linux/lws-generic/release"
cp -r "$UMLIBS/etc/"* "$ROOTDIR/etc"
cp -r "$UMLIBS/usr/"* "$ROOTDIR/usr"
cp -r "$UMLIBS/lib/"* "$ROOTDIR/lib"
