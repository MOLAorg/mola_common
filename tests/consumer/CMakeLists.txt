# ------------------------------------------------------------------------------
#        A Modular Optimization framework for Localization and mApping
#                               (MOLA)
#
# Copyright (C) 2018-2026, Jose Luis Blanco-Claraco, contributors (AUTHORS.md)
# All rights reserved.
# Released under BSD-3. See LICENSE file
# ------------------------------------------------------------------------------

# A downstream project of the sample MOLA module, built by run_smoke_test.sh.
cmake_minimum_required(VERSION 3.22...3.31)
project(consumer LANGUAGES CXX)

find_package(sample_module REQUIRED)

# Finding a MOLA module must not change the build settings of this project:
if(mola_common_FOUND)
  message(FATAL_ERROR "The sample_module config loaded mola_common")
endif()
foreach(var CMAKE_RUNTIME_OUTPUT_DIRECTORY CMAKE_LIBRARY_OUTPUT_DIRECTORY
            CMAKE_ARCHIVE_OUTPUT_DIRECTORY CMAKE_DEBUG_POSTFIX)
  if(DEFINED ${var})
    message(FATAL_ERROR "${var} was set by find_package(sample_module)")
  endif()
endforeach()

add_library(consumer_lib SHARED consumer_lib.cpp)
target_link_libraries(consumer_lib PUBLIC mola::sample_module)
add_executable(consumer main.cpp)
target_link_libraries(consumer consumer_lib)
