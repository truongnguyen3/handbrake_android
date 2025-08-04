#!/bin/bash

# Test script to build only libvorbis
set -e

# Source the main build script to get functions
source ./build-dependencies.sh

# Build just libvorbis for arm64-v8a
echo "Testing libvorbis build for arm64-v8a..."
build_dependency "libvorbis" "arm64-v8a"

echo "libvorbis test build completed!"
