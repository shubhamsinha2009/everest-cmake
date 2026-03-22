#!/bin/bash
# ev-core/container/build.sh: Build logic for container.

set -e

# Load Common Library
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../common/lib" && pwd)"
source "$LIB_DIR/env.sh"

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
    ev_log "Running Container Build for Charge SOM (Cross-Compile)..."
    BUILD_DIR="$EV_ROOT/build-chargesom-container"
    CMAKE_ARGS="-DCMAKE_TOOLCHAIN_FILE=$EV_ROOT/cmake/toolchains/toolchain-chargesom-container.cmake"
else
    ev_log "Running Container Build (Native Container)..."
    BUILD_DIR="$EV_ROOT/build-container"
    CMAKE_ARGS=""
fi

mkdir -p "$BUILD_DIR"

case "$COMMAND" in
    "configure")
        ev_log "Configuring for $PLATFORM..."
        cd "$BUILD_DIR"
        cmake $CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=/usr ..
        ;;
    "build")
        ev_log "Building $TARGET for $PLATFORM..."
        cd "$BUILD_DIR"
        if [ ! -f Makefile ] && [ ! -f build.ninja ]; then
             cmake $CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=/usr ..
        fi
        cmake --build . --target "$TARGET" -j$(nproc)
        ;;
    "clean")
        ev_log "Cleaning container build directory ($PLATFORM)..."
        rm -rf "$BUILD_DIR"
        ;;
esac
