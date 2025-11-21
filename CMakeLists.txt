cmake_minimum_required(VERSION 3.15)

# project name
project(open62541cpp)

# Load Conan helpers (Boost, MSVC flags, etc.)
include(${CMAKE_SOURCE_DIR}/common.cmake)

list(APPEND CMAKE_MODULE_PATH ${CMAKE_BINARY_DIR})

# library name
set(OPEN62541_CPP open62541cpp)

# versioning
set(VERSION_MAJOR 1)
set(VERSION_MINOR 2)
set(VERSION_PATCH 0)

set(PACKAGE_VERSION ${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_PATCH})

set(CPACK_PACKAGE_VERSION_MAJOR ${VERSION_MAJOR})
set(CPACK_PACKAGE_VERSION_MINOR ${VERSION_MINOR})
set(CPACK_PACKAGE_VERSION_PATCH ${VERSION_PATCH})

# output directories
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)

# build options
set(BUILD_EXAMPLES FALSE CACHE BOOL "Build example programs")

# C++ standard + warnings
set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Wall")

set(INCLUDE_INSTALL_DIR include)
set(LIB_INSTALL_DIR lib)

# Sanitizers for Clang Debug
set(UA_CPP_SANITIZE ON)

if(CMAKE_BUILD_TYPE STREQUAL "Debug" AND UA_CPP_SANITIZE AND
        CMAKE_C_COMPILER_ID STREQUAL "Clang")
    message(STATUS "Sanitizer enabled")
    set(SANITIZER_FLAGS "-g -fno-omit-frame-pointer -gline-tables-only -fsanitize=address -fsanitize-address-use-after-scope -fsanitize=leak -fsanitize=undefined")
    if(CMAKE_CXX_COMPILER_VERSION VERSION_LESS 10.0)
        set(SANITIZER_FLAGS "${SANITIZER_FLAGS} -fsanitize-coverage=trace-pc-guard")
    endif()
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} ${SANITIZER_FLAGS}")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${SANITIZER_FLAGS}")
endif()

# MSVC warnings
add_compile_options(/wd4251 /wd4200 /wd4820 /wd4365 /wd4100 /wd4668 /wd4710)

cmake_policy(SET CMP0079 NEW)

# Configure namespace 0 behaviour for open62541 C lib
set(UA_NAMESPACE_ZERO FULL CACHE STRING "" FORCE)

# --- build C library ---
add_subdirectory(open62541)

# Include dirs for C++ wrapper
include_directories("${CMAKE_BINARY_DIR}/exports")
include_directories(${CMAKE_BINARY_DIR}/open62541/src_generated)
include_directories("${CMAKE_SOURCE_DIR}/open62541/include")
include_directories("${CMAKE_SOURCE_DIR}/open62541/arch")
include_directories("${CMAKE_SOURCE_DIR}/open62541/deps")

# --- build C++ wrapper ---
add_subdirectory(src)

# --- optional examples ---
if (BUILD_EXAMPLES)
    add_subdirectory(examples)
endif()
