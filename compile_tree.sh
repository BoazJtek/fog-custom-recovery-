#!/bin/bash
# compile_tree.sh — Build TWRP device trees
set -e
DEVICE=$1
[[ -z "$DEVICE" ]] && echo "Usage: $0 <device_name>" && exit 1
echo "🔨 Building TWRP tree for $DEVICE..."
[[ -d "device/$DEVICE" ]] || { echo "Device dir not found"; exit 1; }
cd device/$DEVICE && make clean && make recovery && echo "✅ Done"
