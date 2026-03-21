#!/bin/bash
# ev-core/local/setup.sh: Setup logic for local host.

set -e

# Load Common Library
LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../common/lib" && pwd)"
source "$LIB_DIR/env.sh"

if [ "$EV_ENV" == "container" ]; then
    ev_error "Cannot run host setup from inside a container."
    exit 1
fi

ev_log "Running Host Bootstrapper..."

# 1. Check for system dependencies
ev_log "Checking for system dependencies..."
for cmd in cmake python3 pip3 gcc g++ unzip; do
    if ! command -v "$cmd" > /dev/null 2>&1; then
        ev_error "Missing command '$cmd'. Please install it using your package manager."
        exit 1
    fi
done

# 2. Setup Python Virtual Environment
ev_log "Setting up Python virtual environment in $EV_ROOT/.venv-host..."
python3 -m venv "$EV_ROOT/.venv-host"
source "$EV_ROOT/.venv-host/bin/activate"

# 3. Install EVerest Tools
ev_log "Installing EVerest tools from source..."
pip install --upgrade pip
pip install -e "$EV_ROOT/repos/everest-core/applications/everest_dev_tool"
pip install -e "$EV_ROOT/repos/everest-core/applications/utils/ev-dev-tools"

ev_log "Host setup complete!"
ev_log "To activate your environment, run: source .venv-host/bin/activate"
