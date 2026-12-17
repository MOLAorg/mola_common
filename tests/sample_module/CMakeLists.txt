# ------------------------------------------------------------------------------
#        A Modular Optimization framework for Localization and mApping
#                               (MOLA)
#
# Copyright (C) 2018-2026, Jose Luis Blanco-Claraco, contributors (AUTHORS.md)
# All rights reserved.
# Released under BSD-3. See LICENSE file
# ------------------------------------------------------------------------------

# A minimal MOLA module, built and installed by run_smoke_test.sh.
cmake_minimum_required(VERSION 3.22...3.31)
project(sample_module LANGUAGES CXX)

find_package(mola_common REQUIRED)

mola_add_library(
  TARGET ${PROJECT_NAME}
  SOURCES src/sample.cpp include/sample_module/sample.h
  CMAKE_DEPENDENCIES
    mola_common
)

mola_add_executable(
  TARGET sample_module_app
  SOURCES src/app.cpp
  LINK_LIBRARIES ${PROJECT_NAME}
)

enable_testing()
mola_add_test(
  TARGET test_sample_module
  SOURCES src/test.cpp
  LINK_LIBRARIES ${PROJECT_NAME}
)
