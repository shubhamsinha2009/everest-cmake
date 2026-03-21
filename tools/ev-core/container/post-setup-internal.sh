#!/bin/bash
# This script runs INSIDE the container after creation.

cd /workspace/repos/minievse

echo "Installing EVerest Development Tools..."

# 1. everest-dev-tool
if [ -d "/workspace/repos/everest-core/applications/everest_dev_tool" ]; then
    if [ -f "/workspace/repos/everest-core/applications/everest_dev_tool/setup.py" ] || [ -f "/workspace/repos/everest-core/applications/everest_dev_tool/pyproject.toml" ]; then
        python3 -m pip install --user --break-system-packages /workspace/repos/everest-core/applications/everest_dev_tool
    else
        echo "everest_dev_tool found but not installable in this everest-core version. Skipping pip install."
    fi
fi

# 2. ev-cli (ev-dev-tools)
if [ -d "/workspace/repos/everest-core/applications/utils/ev-dev-tools" ]; then
    if [ -f "/workspace/repos/everest-core/applications/utils/ev-dev-tools/setup.py" ] || [ -f "/workspace/repos/everest-core/applications/utils/ev-dev-tools/pyproject.toml" ]; then
        python3 -m pip install --user --break-system-packages /workspace/repos/everest-core/applications/utils/ev-dev-tools
    else
        echo "ev-dev-tools found but not installable in this everest-core version. Skipping pip install."
    fi
fi

# 3. Setup Charge SOM Sysroot for Cross-Compilation
echo "Setting up Charge SOM Sysroot..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$SCRIPT_DIR/sysroot.sh"
bash "$SCRIPT_DIR/fix-symlinks.sh"

# 4. Fix CPM Cache Permissions
echo "Ensuring CPM cache permissions..."
sudo chown -R $(id -u):$(id -g) /home/docker/.cache/cpm || true

echo "Done. Please restart your terminal or run 'source ~/.bashrc'."
