#!/bin/bash
# ev-core/local/build.sh: Build logic for local host.

set -e

# Load Common Library
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../common/lib" && pwd)"
source "$LIB_DIR/env.sh"

ev_log "Running Native Host Build..."

COMMAND=${1:-"build"}
TARGET=${2:-"all"}
BUILD_DIR="$EV_ROOT/build-host"

mkdir -p "$BUILD_DIR"

case "$COMMAND" in
    "configure")
        ev_log "Configuring for host..."
        cd "$BUILD_DIR"
        cmake -DCMAKE_INSTALL_PREFIX=/usr ..
        ;;
    "build")
        ev_log "Building $TARGET for host..."
        cd "$BUILD_DIR"
        if [ ! -f Makefile ] && [ ! -f build.ninja ]; then
            cmake -DCMAKE_INSTALL_PREFIX=/usr ..
        fi
        cmake --build . --target "$TARGET" -j$(nproc)
        ;;
    "clean")
        ev_log "Cleaning host build directory..."
        rm -rf "$BUILD_DIR"
        ;;
esac
