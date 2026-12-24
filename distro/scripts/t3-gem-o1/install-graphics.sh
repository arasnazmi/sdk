#!/bin/bash

# Installs TI's Mesa next to the image's own one, in /opt/ti-gpu, and registers
# it with glvnd as an EGL vendor. glvnd asks the vendors in file name order: this
# one answers wherever the GPU can be used, and 50_mesa.json (llvmpipe) takes
# over everywhere else, such as in a VNC session. GLX is not affected.
#
# Built by: task graphics:build MACHINE=t3-gem-o1

set -euo pipefail

WORKDIR="$1"
ROOTDIR="$2"

GPU_PREFIX="$WORKDIR/build/graphics/t3-gem-o1/opt/ti-gpu"
VENDOR_DIR="$ROOTDIR/usr/share/glvnd/egl_vendor.d"

if [ ! -f "$GPU_PREFIX/lib/dri/pvr_dri.so" ]; then
    echo "ERROR: $GPU_PREFIX/lib/dri/pvr_dri.so missing." >&2
    echo "       Run 'task graphics:build MACHINE=t3-gem-o1' first." >&2
    exit 1
fi

# TI's closed libraries are linked against glibc 2.34, Debian 11 has 2.31
if ! grep -qaF 'GLIBC_2.34' "$ROOTDIR/lib/aarch64-linux-gnu/libc.so.6"; then
    echo "WARNING: glibc is too old for the GPU userspace, image stays on software rendering" >&2
    exit 0
fi

mkdir -p "$ROOTDIR/opt" "$VENDOR_DIR"
# The driver is one file under four names, keep it that way
cp -r --preserve=links "$GPU_PREFIX" "$ROOTDIR/opt/"
ln -sf /opt/ti-gpu/egl_vendor.json "$VENDOR_DIR/40_tipvr.json"
