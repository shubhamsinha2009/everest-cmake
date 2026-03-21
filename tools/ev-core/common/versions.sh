# EVerest Charge SOM Version Configuration
# ----------------------------------------
# This file centralizes the versions of the firmware and toolchains 
# used by the dev environment scripts.

# Charge SOM Firmware Version
CHARGESOM_VERSION="0.7.1"

# Keyring URL for RAUC bundle verification
KEYRING_URL="https://chargebyte-docs.readthedocs.io/projects/everest-charge-som/en/everest_charge_som_0.7.0/_static/files/chargebyte-keyring.pem"

# Firmware Image URL
# Note: Update this URL when a new Release is available on GitHub
FIRMWARE_URL="https://github.com/chargebyte/meta-chargebyte-everest/releases/download/Charge-SOM-EVerest_0.7.1/EVerest-Firmware_Charge-SOM-Single-Channel-DC-Carrier-Board_developer_2025-10-17-1049.image"

# Extracted Image Name (internal to the script)
IMAGE_NAME="core-image-minimal-chargesom.ext4"
