#!/bin/bash
# ev-core/container/setup.sh: Setup logic for container.

set -e

# Load Common Library
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../common/lib" && pwd)"
source "$LIB_DIR/env.sh"

if [ "$EV_ENV" == "container" ]; then
    ev_log "Running Container setup..."
    
    # 1. Install internal tools
    bash "$EV_ROOT/tools/ev-core/container/post-setup-internal.sh"
    
    # 2. Population of Sysroot
    bash "$EV_ROOT/tools/ev-core/container/sysroot.sh"
    
    # 3. Fix Symlinks
    bash "$EV_ROOT/tools/ev-core/container/fix-symlinks.sh"
else
    ev_log "Triggering Container setup via Docker Compose..."
    docker-compose run --rm devcontainer bash tools/ev-core/container/setup.sh
fi
