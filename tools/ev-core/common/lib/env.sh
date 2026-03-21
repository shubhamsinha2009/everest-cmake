#!/bin/bash
# ev-core/lib/env.sh: Shared environment detection and logging.

# 1. Environment Detection
if [ -f /.dockerenv ] || [ -f /run/.containerenv ]; then
    export EV_ENV="container"
    export EV_ROOT="/workspace"
else
    export EV_ENV="host"
    # Identify project root relative to tools/ev-core/common/lib/env.sh
    export EV_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../" && pwd)"
fi

# 2. Logging Helpers
function ev_log() {
    echo -e "\033[1;34m[EV]\033[0m $1"
}

function ev_error() {
    echo -e "\033[1;31m[ERROR]\033[0m $1" >&2
}

function ev_warn() {
    echo -e "\033[1;33m[WARN]\033[0m $1"
}
