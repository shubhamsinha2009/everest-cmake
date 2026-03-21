#!/bin/bash
# setup-sysroot.sh: Download and extract Charge SOM firmware for cross-compilation.

set -e

SYSROOT_DIR="/workspace/sysroot/chargesom"
# Verified keyring URL from documentation
KEYRING_URL="https://chargebyte-docs.readthedocs.io/projects/everest-charge-som/en/everest_charge_som_0.7.0/_static/files/chargebyte-keyring.pem"
FIRMWARE_URL="https://github.com/chargebyte/meta-chargebyte-everest/releases/download/Charge-SOM-EVerest_0.7.1/EVerest-Firmware_Charge-SOM-Single-Channel-DC-Carrier-Board_developer_2025-10-17-1049.image"
IMAGE_NAME="core-image-minimal-chargesom.ext4"

# 1. Prepare directories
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
    if [ ! -f "/workspace/sysroot/$FILENAME" ]; then
        curl -L -f "$FIRMWARE_URL" -o "/workspace/sysroot/$FILENAME"
    fi
    
    # If it's a .image (which might be the ext4 itself or a bundle), we handle it
    if [[ "$FILENAME" == *.image ]]; then
        echo "Processing .image file..."
        # If rauc can extract it, it's a bundle
        if rauc info "/workspace/sysroot/$FILENAME" > /dev/null 2>&1; then
            echo "Detected RAUC bundle. Extracting..."
            rauc extract --keyring="$SYSROOT_DIR/chargebyte-keyring.pem" "/workspace/sysroot/$FILENAME" /tmp/sysroot-bundle
            mv /tmp/sysroot-bundle/core-image-minimal-chargesom.ext4 "$SYSROOT_DIR/$IMAGE_NAME"
        else
            echo "Not a RAUC bundle. Assuming it is a SquashFS-wrapped ext4 or a direct ext4 image."
            IMAGE_SOURCE="/workspace/sysroot/$FILENAME"
            
            echo "Extracting filesystem content..."
            # Use -y for non-interactive overwrite
            if 7z x -y "$IMAGE_SOURCE" -o"$SYSROOT_DIR"; then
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
    elif [ -f "/workspace/sysroot/$(basename "$FIRMWARE_URL")" ]; then
        # Check if the downloaded file IS the ext4 (it might be if it wasn't a bundle)
        EXT4_PATH="/workspace/sysroot/$(basename "$FIRMWARE_URL")"
    fi

    if [ -f "$EXT4_PATH" ]; then
        echo "Attempting to extract $EXT4_PATH using 7z..."
        7z x -y "$EXT4_PATH" -o"$SYSROOT_DIR"
        
        # If usr is still missing, 7z failed to open the EXT4. Use debugfs.
        if [ ! -d "$SYSROOT_DIR/usr" ]; then
            echo "7z could not extract EXT4 content. Using debugfs..."
            if command -v debugfs > /dev/null 2>&1; then
                # debugfs rdump extracts everything from / to the -o directory
                # We need to be inside the target directory for rdump to work correctly
                cd "$SYSROOT_DIR"
                sudo debugfs -R "rdump / ." "$EXT4_PATH" > /dev/null 2>&1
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
    rm -f "/workspace/sysroot/$(basename "$FIRMWARE_URL")"
    rm -rf /tmp/sysroot-bundle
else
    echo "ERROR: Sysroot extraction failed. '/usr' directory not found in $SYSROOT_DIR"
    exit 1
fi
