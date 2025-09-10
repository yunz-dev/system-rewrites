#!/bin/bash
# Wrapper script to build and test the regex implementation

set -e # Exit early if any commands fail

# Build the project
echo "Building project..."
cargo build

# Determine the executable path
EXECUTABLE="./target/debug/grep-rewrite-rust"

# Check if executable was created
if [ ! -f "$EXECUTABLE" ]; then
  echo "Error: Build failed - executable not found at $EXECUTABLE"
  exit 1
fi

# Make sure it's executable
chmod +x "$EXECUTABLE"

# Pass all arguments to the test script, plus the executable path
echo "Running tests..."
../test.sh "$@" "$EXECUTABLE"
