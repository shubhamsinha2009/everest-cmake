#!/bin/bash
# maintenance.sh: Keep your EVerest workspace lean and mean.

# 1. Clean build directories
echo "Cleaning build directories..."
rm -rf build_local/*
rm -rf build_chargesom/*

# 2. Prune Docker (removes unused containers, networks, and dangling images)
echo "Pruning Docker resources..."
docker system prune -f

# 3. Prune Docker build cache (reclaims significant space)
echo "Pruning Docker builder cache..."
docker builder prune -f

# 4. Empty system trash
echo "Emptying system trash..."
sudo rm -rf /home/shubhamsinha2009/.local/share/Trash/*

echo "Maintenance complete. Disk usage after cleanup:"
df -h /home/shubhamsinha2009/
