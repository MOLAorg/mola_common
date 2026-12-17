#!/bin/bash
# ------------------------------------------------------------------------------
#        A Modular Optimization framework for Localization and mApping
#                               (MOLA)
#
# Copyright (C) 2018-2026, Jose Luis Blanco-Claraco, contributors (AUTHORS.md)
# All rights reserved.
# Released under BSD-3. See LICENSE file
# ------------------------------------------------------------------------------
#
# Builds, tests and installs a minimal MOLA module with the mola_common CMake
# functions, then builds and runs a downstream project that uses it.
# mola_common must be findable by CMake (sourced ROS environment, or
# CMAKE_PREFIX_PATH).
#
# Usage: tests/run_smoke_test.sh <work_dir>

set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: $0 <work_dir>" >&2
  exit 1
fi
TESTS_DIR=$(cd "$(dirname "$0")" && pwd)
WORK=$1
rm -rf "$WORK"
mkdir -p "$WORK"
WORK=$(cd "$WORK" && pwd)

fail() {
  echo "FAILED: $*" >&2
  exit 1
}

# The module reads its version from package.xml. It is generated here, so that
# package tools (colcon, bloom...) never see a second package in this repo.
cp -r "$TESTS_DIR/sample_module" "$WORK/"
cat > "$WORK/sample_module/package.xml" <<'EOF'
<?xml version="1.0"?>
<package format="3">
  <name>sample_module</name>
  <version>1.2.3</version>
  <description>mola_common smoke test module</description>
  <maintainer email="nobody@example.com">nobody</maintainer>
  <license>BSD-3-Clause</license>
</package>
EOF

echo "### Sample MOLA module: build, test, install"
cmake -S "$WORK/sample_module" -B "$WORK/build-module" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$WORK/install"
cmake --build "$WORK/build-module" -j"$(nproc)"
(cd "$WORK/build-module" && ctest --output-on-failure)
cmake --install "$WORK/build-module"

# MOLA modules themselves keep the mola_common build settings:
[ -x "$WORK/build-module/bin/sample_module_app" ] \
  || fail "the module executable is not in <build>/bin"
"$WORK/build-module/bin/sample_module_app" || fail "the module executable failed"
# Version and SOVERSION come from package.xml:
[ -e "$WORK/install/lib/libsample_module.so.1.2.3" ] \
  || fail "libsample_module.so.1.2.3 was not installed"
config="$WORK/install/lib/sample_module/cmake/sample_module-config.cmake"
[ -f "$config" ] || fail "missing $config"
if grep -q "mola_common" "$config"; then
  fail "the installed module config loads mola_common"
fi

echo "### Downstream project (Debug)"
cmake -S "$TESTS_DIR/consumer" -B "$WORK/build-consumer" \
  -DCMAKE_BUILD_TYPE=Debug -DCMAKE_PREFIX_PATH="$WORK/install"
cmake --build "$WORK/build-consumer" -j"$(nproc)"
# No output dirs nor "-dbg" postfix inherited from mola_common:
[ -e "$WORK/build-consumer/libconsumer_lib.so" ] \
  || fail "unexpected library name or location in the downstream project"
LD_LIBRARY_PATH="$WORK/install/lib:${LD_LIBRARY_PATH:-}" "$WORK/build-consumer/consumer" \
  || fail "the downstream executable failed"

echo "### Smoke test passed"
