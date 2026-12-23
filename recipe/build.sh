#!/bin/bash
set -ex

cmake -B build-cmake -S . \
  ${CMAKE_ARGS} \
  -DBUILD_SHARED_LIBS="ON" \
  -DBUILD_TESTING="OFF" \
  -DLIBXSMM_FORTRAN="ON" \
  -GNinja
cmake --build build-cmake --parallel "${CPU_COUNT}"
cmake --install build-cmake

# Drop the bundled documentation (PDFs and images), which doubles the package size
rm -rf "${PREFIX}/share/doc/libxsmm"
