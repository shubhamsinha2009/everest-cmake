#!/bin/bash
# fix-symlinks.sh: Final performance-optimized version

set -e

# Use the first argument as target dir, fallback to /workspace/sysroot/chargesom
TARGET_DIR="${1:-/workspace/sysroot/chargesom}"

echo "Scanning for broken symlinks in $TARGET_DIR..."

if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Directory $TARGET_DIR does not exist."
    exit 1
fi

cd "$TARGET_DIR"

# Find small files (less than 1024 bytes) in lib directories
# Using -size -1024c for exact byte match compatibility
find usr/lib lib -maxdepth 3 -type f -size -1024c -exec bash -c '
for file; do
    # Read the first line safely without using xargs
    read -r CONTENT < "$file" || true
    # Trim potential whitespace/carriage returns
    CONTENT=$(echo "$CONTENT" | tr -d "\r\n " )
    
    # Heuristic: must contain .so and have no spaces
    if [[ "$CONTENT" == *.so* ]]; then
        DIR=$(dirname "$file")
        TARGET="$DIR/$CONTENT"
        
        # If the target exists and its not the file itself, it was likely meant to be a symlink
        if [ -f "$TARGET" ] && [ "$CONTENT" != "$(basename "$file")" ]; then
            # Verify the source is NOT an ELF binary (0x7F ELF)
            if ! head -c 4 "$file" | grep -q "ELF"; then
                echo "Fixing symlink: $file -> $CONTENT"
                rm "$file"
                ln -s "$CONTENT" "$file"
            fi
        fi
    fi
done' bash {} +

echo "Symlink fix complete."
