#!/bin/bash
# This script runs on the HOST during dev container initialization.

# Ensure we are in the workspace root
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "$DIR/.." && pwd)"
cd "$WORKSPACE_ROOT"

echo "Checking dependencies in $WORKSPACE_ROOT..."

# 1. Update submodules
echo "Updating Git submodules..."
git submodule update --init --recursive

echo "Setup complete."
