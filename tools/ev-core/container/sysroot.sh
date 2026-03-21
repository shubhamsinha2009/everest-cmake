#!/bin/bash
# setup-sysroot.sh: Download and extract Charge SOM firmware for cross-compilation.

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
SYSROOT_DIR="$PROJECT_ROOT/sysroot/chargesom"
# Load centralized versions
# Look in ../common/versions.sh relative to this script
VERSIONS_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../common" && pwd)/versions.sh"
if [ -f "$VERSIONS_FILE" ]; then
    source "$VERSIONS_FILE"
else
    echo "ERROR: tools/ev-core/common/versions.sh not found!"
    exit 1
fi

# 1. Prepare directories
if [ -d "$SYSROOT_DIR/usr" ]; then
    echo "Sysroot already populated in $SYSROOT_DIR. Skipping setup."
    exit 0
fi
mkdir -p "$SYSROOT_DIR"

# 2. Download Keyring
if [ ! -f "$SYSROOT_DIR/chargebyte-keyring.pem" ] || [ $(stat -c%s "$SYSROOT_DIR/chargebyte-keyring.pem") -lt 100 ]; then
    echo "Downloading chargebyte keyring..."
    if curl -L -f "$KEYRING_URL" -o "$SYSROOT_DIR/chargebyte-keyring.pem"; then
        echo "Successfully downloaded keyring."
    else
        echo "WARNING: Could not download keyring automatically from $KEYRING_URL"
        echo "Please download 'chargebyte-keyring.pem' manually and place it in $SYSROOT_DIR/"
    fi
fi

# 3. Handle Firmware Image
if [ ! -f "$SYSROOT_DIR/$IMAGE_NAME" ] && [ ! -d "$SYSROOT_DIR/usr" ]; then
    echo "Firmware image not found in sysroot. Downloading..."
    # Download the provided image URL
    FILENAME=$(basename "$FIRMWARE_URL")
    LOCAL_FILE="$PROJECT_ROOT/sysroot/$FILENAME"
    EXPECTED_SIZE=$(curl -L -sI "$FIRMWARE_URL" | grep -i content-length | awk '{print $2}' | tr -d '\r')
    
    if [ ! -f "$LOCAL_FILE" ] || [ "$(stat -c%s "$LOCAL_FILE")" != "$EXPECTED_SIZE" ]; then
        echo "Downloading firmware image (Expected size: $EXPECTED_SIZE bytes)..."
        curl -L -f "$FIRMWARE_URL" -o "$LOCAL_FILE.tmp"
        mv "$LOCAL_FILE.tmp" "$LOCAL_FILE"
    fi
    
    # If it's a .image (which might be the ext4 itself or a bundle), we handle it
    if [[ "$FILENAME" == *.image ]]; then
        echo "Processing .image file..."
        # If rauc can extract it, it's a bundle
        if rauc info "$PROJECT_ROOT/sysroot/$FILENAME" > /dev/null 2>&1; then
            echo "Detected RAUC bundle. Extracting..."
            rauc extract --keyring="$SYSROOT_DIR/chargebyte-keyring.pem" "$PROJECT_ROOT/sysroot/$FILENAME" /tmp/sysroot-bundle
            mv /tmp/sysroot-bundle/core-image-minimal-chargesom.ext4 "$SYSROOT_DIR/$IMAGE_NAME"
        else
            echo "Not a RAUC bundle. Assuming it is a SquashFS-wrapped ext4 or a direct ext4 image."
            IMAGE_SOURCE="$PROJECT_ROOT/sysroot/$FILENAME"
            
            echo "Extracting filesystem content..."
            # Use 7zz if 7z is not available
            ZIP_CMD="7z"
            if ! command -v 7z > /dev/null 2>&1 && command -v 7zz > /dev/null 2>&1; then
                ZIP_CMD="7zz"
            fi
            
            # Use -y for non-interactive overwrite
            if $ZIP_CMD x -y "$IMAGE_SOURCE" -o"$SYSROOT_DIR"; then
                echo "Extraction successful."
            else
                echo "7z extraction failed. Attempting direct copy..."
                cp "$IMAGE_SOURCE" "$SYSROOT_DIR/$IMAGE_NAME"
            fi
        fi
    fi
fi

# 4. Final extraction of the ext4 content
if [ ! -d "$SYSROOT_DIR/usr" ]; then
    echo "Extracting final filesystem folders..."
    EXT4_PATH=""
    if [ -f "$SYSROOT_DIR/$IMAGE_NAME" ]; then
        EXT4_PATH="$SYSROOT_DIR/$IMAGE_NAME"
    elif [ -f "$PROJECT_ROOT/sysroot/$(basename "$FIRMWARE_URL")" ]; then
        # Check if the downloaded file IS the ext4 (it might be if it wasn't a bundle)
        EXT4_PATH="$PROJECT_ROOT/sysroot/$(basename "$FIRMWARE_URL")"
    fi

    if [ -f "$EXT4_PATH" ]; then
        echo "Attempting to extract $EXT4_PATH..."
        
        # Check if it's a SquashFS image
        if file "$EXT4_PATH" | grep -i "SquashFS" > /dev/null; then
            echo "Detected SquashFS image. Using unsquashfs..."
            unsquashfs -f -l "$EXT4_PATH" > /dev/null 2>&1 || { echo "WARNING: SquashFS detection false positive. Falling back..."; false; } && \
            unsquashfs -f -d "$SYSROOT_DIR" "$EXT4_PATH"
        fi
            ZIP_CMD="7z"
            if ! command -v 7z > /dev/null 2>&1 && command -v 7zz > /dev/null 2>&1; then
                ZIP_CMD="7zz"
            fi
            $ZIP_CMD x -y "$EXT4_PATH" -o"$SYSROOT_DIR" || true
        fi
        
        # If usr is still missing, 7z failed to open the EXT4. Use debugfs.
        if [ ! -d "$SYSROOT_DIR/usr" ]; then
            echo "7z/7zz could not extract EXT4 content. Using debugfs..."
            DBGFS_CMD="/usr/sbin/debugfs"
            if [ ! -x "$DBGFS_CMD" ]; then
                DBGFS_CMD="/sbin/debugfs"
            fi
            
            if command -v "$DBGFS_CMD" > /dev/null 2>&1; then
                # debugfs rdump extracts everything from / to the -o directory
                # We need to be inside the target directory for rdump to work correctly
                cd "$SYSROOT_DIR"
                sudo "$DBGFS_CMD" -R "rdump / ." "$EXT4_PATH" > /dev/null 2>&1
                cd - > /dev/null
            else
                echo "Error: 'debugfs' not found. Please rebuild the container to install 'e2fsprogs'."
                exit 1
            fi
        fi
    fi
fi

if [ -d "$SYSROOT_DIR/usr" ]; then
    echo "Sysroot extraction complete."
    # 5. Cleanup to save space
    echo "Cleaning up large image files..."
    rm -f "$SYSROOT_DIR/$IMAGE_NAME"
    rm -f "$PROJECT_ROOT/sysroot/$(basename "$FIRMWARE_URL")"
    rm -rf /tmp/sysroot-bundle
else
    echo "ERROR: Sysroot extraction failed. '/usr' directory not found in $SYSROOT_DIR"
    exit 1
fi
