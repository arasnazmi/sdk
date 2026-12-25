#!/bin/bash

# Installs TI's Mesa next to the image's own one, in /opt/ti-gpu, and registers
# it in the two places where programs look for a driver:
#
# - glvnd, as an EGL vendor. The vendors are asked in file name order: this one
#   answers wherever the GPU can be used, and 50_mesa.json (llvmpipe) takes over
#   everywhere else, such as in a VNC session.
# - libgbm, as the backend for the tidss display driver. This is for programs
#   that draw straight to the display.
#
# GLX is not affected.
#
# Built by: task graphics:build MACHINE=t3-gem-o1

set -euo pipefail

WORKDIR="$1"
ROOTDIR="$2"

GPU_PREFIX="$WORKDIR/build/graphics/t3-gem-o1/opt/ti-gpu"
VENDOR_DIR="$ROOTDIR/usr/share/glvnd/egl_vendor.d"
GBM_DIR="$ROOTDIR/usr/lib/aarch64-linux-gnu/gbm"

for file in lib/dri/pvr_dri.so lib/tidss_gbm.so egl_vendor.json; do
    if [ ! -f "$GPU_PREFIX/$file" ]; then
        echo "ERROR: $GPU_PREFIX/$file missing or from an older version." >&2
        echo "       Run 'task graphics:build MACHINE=t3-gem-o1' first." >&2
        exit 1
    fi
done

# TI's closed libraries are linked against glibc 2.34, Debian 11 has 2.31
if ! grep -qaF 'GLIBC_2.34' "$ROOTDIR/lib/aarch64-linux-gnu/libc.so.6"; then
    echo "WARNING: glibc is too old for the GPU userspace, image stays on software rendering" >&2
    exit 0
fi

mkdir -p "$ROOTDIR/opt" "$VENDOR_DIR" "$GBM_DIR"
# The driver is one file under four names, keep it that way
cp -r --preserve=links "$GPU_PREFIX" "$ROOTDIR/opt/"
ln -sf /opt/ti-gpu/egl_vendor.json "$VENDOR_DIR/40_tipvr.json"
ln -sf /opt/ti-gpu/lib/tidss_gbm.so "$GBM_DIR/tidss_gbm.so"
