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

EXTRA_ARGS=()
for arg in "$@"; do
    case "$arg" in
        "chargesom"|"native") PLATFORM="$arg" ;;
        -j*)
            EV_PARALLEL_JOBS="${arg#-j}" # Handle -jN
            if [ -z "$EV_PARALLEL_JOBS" ]; then
                # Handle cases like -j 4 (though -j4 is more common)
                EV_PARALLEL_JOBS="auto" # Will be handled by next arg? No, let's keep it simple for now and only supporting -jN
            fi
            ;;
        *) 
            if [[ "$arg" == -* ]]; then
                EXTRA_ARGS+=("$arg")
            else
                TARGET="$arg"
            fi
            ;;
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

# Enable ccache if available
if command -v ccache >/dev/null 2>&1; then
    CMAKE_ARGS="$CMAKE_ARGS -DCMAKE_CXX_COMPILER_LAUNCHER=ccache -DCMAKE_C_COMPILER_LAUNCHER=ccache"
fi

# Use Ninja if available
GENERATOR_ARGS=""
if command -v ninja >/dev/null 2>&1; then
    GENERATOR_ARGS="-G Ninja"
fi

mkdir -p "$BUILD_DIR"

case "$COMMAND" in
    "configure")
        ev_log "Configuring for $PLATFORM (Generator: ${GENERATOR_ARGS:-"Default"})..."
        cd "$BUILD_DIR"
        cmake $GENERATOR_ARGS $CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=/usr ..
        ;;
    "build")
        cd "$BUILD_DIR"
        # If generator changed or directory is empty, re-configure
        if [ ! -f Makefile ] && [ ! -f build.ninja ]; then
             ev_log "First time build or generator missing, configuring..."
             cmake $GENERATOR_ARGS $CMAKE_ARGS -DCMAKE_INSTALL_PREFIX=/usr ..
        fi
        # Determine parallel jobs: honor EV_PARALLEL_JOBS (from env or -j flag), 
        # otherwise use reasonable default for a 6-8GB RAM machine.
        if [ -n "$EV_PARALLEL_JOBS" ] && [ "$EV_PARALLEL_JOBS" != "auto" ]; then
            JOBS="$EV_PARALLEL_JOBS"
        else
            NPROC=$(nproc)
            if [ "$PLATFORM" == "native" ] && [ "$NPROC" -gt 4 ]; then
                # Cap native builds at 4 jobs by default to avoid OOM on 8-core/8GB machines
                JOBS=4
            else
                JOBS=$NPROC
            fi
        fi

        ev_log "Building $TARGET for $PLATFORM (Jobs: $JOBS)..."
        cmake --build . --target "$TARGET" -j"$JOBS" "${EXTRA_ARGS[@]}"
        ;;
    "clean")
        ev_log "Cleaning container build directory ($PLATFORM)..."
        rm -rf "$BUILD_DIR"
        ;;
esac
