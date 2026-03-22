#!/bin/bash
# ev-core/local/build.sh: Build logic for local host.

set -e

# Load Common Library
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../common/lib" && pwd)"
source "$LIB_DIR/env.sh"

ev_log "Running Native Host Build..."

COMMAND=${1:-"build"}
TARGET="all"
PLATFORM="native"

shift || true

for arg in "$@"; do
    case "$arg" in
        "chargesom"|"native") PLATFORM="$arg" ;;
        *) TARGET="$arg" ;;
    esac
done

if [ "$PLATFORM" == "chargesom" ]; then
    ev_log "Running Host Build for Charge SOM (Cross-Compile)..."
    BUILD_DIR="$EV_ROOT/build-chargesom-host"
    CMAKE_ARGS="-DCMAKE_TOOLCHAIN_FILE=$EV_ROOT/cmake/toolchains/toolchain-chargesom-host.cmake"
else
    ev_log "Running Native Host Build..."
    BUILD_DIR="$EV_ROOT/build-host"
    CMAKE_ARGS=""
fi

mkdir -p "$BUILD_DIR"

case "$COMMAND" in
    "configure")
        ev_log "Configuring for $PLATFORM on host..."
        cd "$BUILD_DIR"
        cmake $CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=/usr ..
        ;;
    "build")
        ev_log "Building $TARGET for $PLATFORM on host..."
        cd "$BUILD_DIR"
        if [ ! -f Makefile ] && [ ! -f build.ninja ]; then
            cmake $CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=/usr ..
        fi
        cmake --build . --target "$TARGET" -j$(nproc)
        ;;
    "clean")
        ev_log "Cleaning host build directory..."
        rm -rf "$BUILD_DIR"
        ;;
esac
