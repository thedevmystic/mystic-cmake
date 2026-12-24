# --------------------------------------------------------------------------------------------------
# Copyright 2026-present The Mystic Framework Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# --------------------------------------------------------------------------------------------------
# File: MysticDependency.cmake
# Description: This CMake module is used to manage dependencies for the Mystic Framework.
# Author: thedevmystic (Surya) <thedevmystic@gmail.com>
# License: Apache License 2.0
# --------------------------------------------------------------------------------------------------
# Dependencies can be classified into two categories:
# 1. First-party dependencies: These are modules that are part of the Mystic Framework itself. We
#    call it "Modules" in the MFW.
# 2. Third-party dependencies: These are external libraries or modules that the Mystic Framework
#    relies on or your own project may rely on.
#
# This file provides a unified way to manage both types of dependencies, allowing for easy
# integration and version control.
#
# The dependency information is provided in project.json (or equivalent) file. This file also
# contains project metadata, such as the project name, version, and other relevant information.
# To see those, check `MysticProject.cmake`.
#
# So, the project.json file may look like this:
# {
#   ...Other project metadata...
#   "dependencies": {
#     "modules": [
#       {
#         "name": "module1",
#         "version": "latest",
#         "force_find_package": false
#       },
#       {
#         "name": "module2",
#         "version": "a.b.c"
#       }
#     ],
#     "third_party": [
#       {
#         "name": "library1",
#         "version": "p.q.r",
#         "git_url": "https://github.com/user/library1.git",
#         "git_tag": "v1.2.3",
#         "force_find_package": false
#       },
#       {
#         "name": "library2",
#         "version": "s.t.u",
#         "git_url": "https://github.com/user/library2.git",
#         "cmake_options": ["SOME_OPTION=ON", "ANOTHER_OPTION=OFF"]
#       }
#     ]
#   }
# }
#
# The "dependencies" section contains two subsections:
# 1. "modules": This subsection lists the first-party modules that the project depends on
#    as objects containing "name", "version", and an optional "force_find_package" boolean.
# 2. "third_party": This subsection lists the external libraries that are not part of the Mystic
#    Framework. Each entry is an object specifying "name", "version", "git_url", and optional
#    "git_tag" (defaults to "main") and "force_find_package" (defaults to false).
#
# A note on behavior: We first try to import the dependency using find_package. If it is not found,
# we will fetch it from its Git URL using FetchContent. The fallback happens without any issues,
# but if we want to force find_package only (for certain system packages), set
# `"force_find_package": true` on the dependency entry in your project.json file:
# {
#   "dependencies": {
#     "third_party": [
#       {
#         "name": "library1",
#         "version": "p.q.r",
#         "git_url": "https://github.com/user/library1.git",
#         "force_find_package": true
#       }
#     ]
#   }
# }
#
# Usage:
# # To use this file, include it in your CMakeLists.txt file and call it:
# include(MysticDependency)
# mystic_generate_dependencies()
#
# This file requires Python to be installed on the system, as it uses Python script to generate the
# dependency information from the project.json file.
# --------------------------------------------------------------------------------------------------

include(FetchContent)
include("${CMAKE_CURRENT_LIST_DIR}/MysticMessage.cmake")
include("${CMAKE_CURRENT_LIST_DIR}/PrivateHelpers.cmake")

function(_mystic_find_package ARG_NAME ARG_VERSION ARG_FORCE_FIND_PACKAGE)
  # Get the project prefix
  get_property(PROJECT_PREFIX DIRECTORY PROPERTY _MYSTIC_PROJECT_PREFIX)

  if(NOT PROJECT_PREFIX)
    mystic_message(FATAL_ERROR "Project prefix not set. Ensure that 'mystic_project' is called before 'mystic_import_dependency'.")
  endif()

  _mystic_to_constant_case("${ARG_NAME}" NAME_CONSTANT)
  set(USE_SYSTEM_VAR "${PROJECT_PREFIX}_USE_SYSTEM_${NAME_CONSTANT}")

  if(NOT ${USE_SYSTEM_VAR} AND NOT ARG_FORCE_FIND_PACKAGE)
    return()
  endif()

  if(NOT ${USE_SYSTEM_VAR} AND ARG_FORCE_FIND_PACKAGE)
    mystic_message(STATUS "FORCE_FIND_PACKAGE set for ${ARG_NAME}; searching system package despite ${USE_SYSTEM_VAR}=OFF.")
  else()
    mystic_message(STATUS "Searching for system-installed ${ARG_NAME}...")
  endif()

  set(_find_args "${ARG_NAME}")
  if(ARG_VERSION)
    list(APPEND _find_args "${ARG_VERSION}")
  endif()
  if(ARG_FORCE_FIND_PACKAGE)
    list(APPEND _find_args REQUIRED)
  else()
    list(APPEND _find_args QUIET)
  endif()
  list(APPEND _find_args GLOBAL)

  find_package(${_find_args})

  if(${ARG_NAME}_FOUND OR TARGET ${ARG_NAME}::${ARG_NAME})
    mystic_message(STATUS "Found system-installed ${ARG_NAME}.")
    set(_MYSTIC_FOUND TRUE PARENT_SCOPE)
    return()
  endif()

  if(ARG_FORCE_FIND_PACKAGE)
    mystic_message(FATAL_ERROR "System-installed ${ARG_NAME} not found, and FORCE_FIND_PACKAGE is set. Aborting.")
  else()
    mystic_message(WARNING "System-installed ${ARG_NAME} not found. Falling back to FetchContent.")
  endif()
endfunction()

function(_mystic_fetch ARG_NAME ARG_GIT_URL ARG_GIT_TAG)
  if(NOT ARG_GIT_URL)
    mystic_message(FATAL_ERROR "GIT_URL not provided for ${ARG_NAME}. Cannot fetch the dependency.")
    return()
  endif()

  # Set default GIT_TAG to "main" if not provided
  if(NOT ARG_GIT_TAG)
    set(ARG_GIT_TAG "main")
  endif()

  string(TOLOWER "${ARG_NAME}" NAME_LOWER)

  mystic_message(STATUS "Fetching ${ARG_NAME} from ${ARG_GIT_URL}...")
  list(APPEND CMAKE_MESSAGE_INDENT "  ")
  FetchContent_Declare(
    ${NAME_LOWER}
    GIT_REPOSITORY ${ARG_GIT_URL}
    GIT_TAG ${ARG_GIT_TAG}
  )
  FetchContent_MakeAvailable(${NAME_LOWER})
  list(POP_BACK CMAKE_MESSAGE_INDENT)
  mystic_message(STATUS "Fetched ${ARG_NAME} from ${ARG_GIT_URL}.")
endfunction()

# --------------------------------------------------------------------------------------------------
# Function: mystic_import_dependency
# Description: Imports a dependency into the project. This function handles both first-party
# modules and third-party libraries.
# Args:
#  - NAME: Name of the dependency, e.g., Catch2 (on find_package).
#  - VERSION: Version of the dependency, e.g., 2.13.7
#  - GIT_URL: URL of the Git repository (Optional if only using system-installed libraries).
#  - GIT_TAG: Library's Git Tag. (Optional, defaults to the "main" branch). When VERSION is set to
#    "latest", this will be automatically set to "main" and override any provided value.
#  - FORCE_FIND_PACKAGE: Flag to force find_package even if the dependency is not found in the
#    system (Optional).
# --------------------------------------------------------------------------------------------------
function(mystic_import_dependency NAME)
  set(options "FORCE_FIND_PACKAGE")
  set(singleValueArgs "VERSION" "GIT_URL" "GIT_TAG")
  set(multiValueArgs "")

  cmake_parse_arguments(
    ARG
    "${options}"
    "${singleValueArgs}"
    "${multiValueArgs}"
    ${ARGN}
  )

  # Disable ASCII Banner during import
  set(MYSTIC_ASCII_BANNER_DISABLE TRUE)

  # Check if unprocessed arguments exist
  if(ARG_UNPARSED_ARGUMENTS)
    mystic_message(FATAL_ERROR "mystic_import_dependency received unknown arguments: ${ARG_UNPARSED_ARGUMENTS}")
  endif()

  set(_MYSTIC_FOUND FALSE)

  if ("${ARG_VERSION}" STREQUAL "latest" AND NOT ARG_FORCE_FIND_PACKAGE)
    mystic_message(STATUS "Using latest version of ${NAME}. Ignoring system-installed and fetching from Git URL.")
    set(ARG_GIT_TAG "main")
  else()
    _mystic_find_package("${NAME}" "${ARG_VERSION}" "${ARG_FORCE_FIND_PACKAGE}")
  endif()

  if (NOT _MYSTIC_FOUND)
    _mystic_fetch("${NAME}" "${ARG_GIT_URL}" "${ARG_GIT_TAG}")
  endif()

  unset(MYSTIC_ASCII_BANNER_DISABLE)
endfunction()

# --------------------------------------------------------------------------------------------------
# Function: mystic_import_test_framework
# Description: Specialization of `mystic_import_dependency()` for importing test frameworks. This
# function respects the testing option `${PROJECT_PREFIX}_ENABLE_TESTING` and will only import the
# test framework if testing is enabled.
# Args: Same as `mystic_import_dependency()`.
# --------------------------------------------------------------------------------------------------
function(mystic_import_test_framework NAME)
  set(options "FORCE_FIND_PACKAGE")
  set(singleValueArgs "VERSION" "GIT_URL" "GIT_TAG")
  set(multiValueArgs "")

  cmake_parse_arguments(
    ARG
    "${options}"
    "${singleValueArgs}"
    "${multiValueArgs}"
    ${ARGN}
  )

  if(ARG_UNPARSED_ARGUMENTS)
    mystic_message(FATAL_ERROR "mystic_import_test_framework received unknown arguments: ${ARG_UNPARSED_ARGUMENTS}")
  endif()

  # Get the project prefix
  get_property(PROJECT_PREFIX DIRECTORY PROPERTY _MYSTIC_PROJECT_PREFIX)

  if(NOT PROJECT_PREFIX)
    mystic_message(FATAL_ERROR "Project prefix not set. Ensure that 'mystic_project' is called before 'mystic_import_test_framework'.")
  endif()

  # Check if testing is enabled for the project
  if(NOT ${PROJECT_PREFIX}_ENABLE_TESTING)
    mystic_message(STATUS "Testing is disabled for this project. Skipping import of test framework ${NAME}.")
    return()
  endif()

  # Set Forward args
  set(_fwd_args "${NAME}")
  if(ARG_VERSION)
    list(APPEND _fwd_args VERSION "${ARG_VERSION}")
  endif()
  if(ARG_GIT_URL)
    list(APPEND _fwd_args GIT_URL "${ARG_GIT_URL}")
  endif()
  if(ARG_GIT_TAG)
    list(APPEND _fwd_args GIT_TAG "${ARG_GIT_TAG}")
  endif()
  if(ARG_FORCE_FIND_PACKAGE)
    list(APPEND _fwd_args FORCE_FIND_PACKAGE)
  endif()

  # Import the test framework using the standard dependency import function
  mystic_import_dependency(${_fwd_args})
endfunction()

# --------------------------------------------------------------------------------------------------
# Function: mystic_generate_dependencies
# Description: Generates the dependency information from the project.json file and creates a
# MysticDependencyInfo.cmake file that contains `mystic_import_dependency()` calls for all the
# dependencies in the project.json file.
# Args:
#   JSON_PATH: The path to the project.json file (optional, default is
#   "${CMAKE_CURRENT_SOURCE_DIR}/project.json")
# --------------------------------------------------------------------------------------------------
function(mystic_generate_dependencies)
  set(options "")
  set(singleValueArgs "JSON_PATH")
  set(multiValueArgs "")

  cmake_parse_arguments(
    ARG
    "${options}"
    "${singleValueArgs}"
    "${multiValueArgs}"
    ${ARGN}
  )

  if(ARG_UNPARSED_ARGUMENTS)
    mystic_message(FATAL_ERROR "mystic_generate_dependencies received unknown arguments: ${ARG_UNPARSED_ARGUMENTS}")
  endif()

  # Determine the path to the project.json file. If JSON_PATH is provided, use it; otherwise, use
  # the default path.
  if(ARG_JSON_PATH)
    set(PROJECT_JSON_PATH "${ARG_JSON_PATH}")
  else()
    set(PROJECT_JSON_PATH "${CMAKE_CURRENT_SOURCE_DIR}/project.json")
  endif()

  # Check if the project.json file exists
  if(NOT EXISTS "${PROJECT_JSON_PATH}")
    mystic_message(FATAL_ERROR "project.json file not found at ${PROJECT_JSON_PATH}. Please ensure the file exists.")
  endif()

  # Find Python interpreter
  find_package(Python3 REQUIRED COMPONENTS Interpreter)

  # Counts indent based on current message indent level
  string(LENGTH "${CMAKE_MESSAGE_INDENT}" _MYSTIC_INDENT_LEVEL)

  # Generate the MysticDependencyInfo.cmake file using the Python script
  execute_process(
    COMMAND "${Python3_EXECUTABLE}" "${_MYSTIC_CURRENT_DIR}/scripts/gen_dependency_info.py" "${PROJECT_JSON_PATH}" "${CMAKE_CURRENT_BINARY_DIR}/MysticDependencyInfo.cmake" "--indent=${_MYSTIC_INDENT_LEVEL}"
    RESULT_VARIABLE _MYSTIC_DEPENDENCY_PYTHON_RESULT
  )
  if (NOT _MYSTIC_DEPENDENCY_PYTHON_RESULT EQUAL 0)
    mystic_message(FATAL_ERROR "Failed to generate MysticDependencyInfo.cmake from project.json at ${PROJECT_JSON_PATH}. Ensure the file exists and is valid JSON.")
  endif()

  mystic_message(STATUS "Starting to import dependencies...")
  # Include the generated MysticDependencyInfo.cmake file to import the dependencies.
  include("${CMAKE_CURRENT_BINARY_DIR}/MysticDependencyInfo.cmake")
  mystic_message(STATUS "Finished importing dependencies. Done!")
endfunction()
