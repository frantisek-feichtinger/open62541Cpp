# Common CMAKE definitions
set(CMAKE_INSTALL_PREFIX /usr/local)

# Find the open62541 C library we build ourselves
find_library(OPEN62541 open62541 ../open62541/build/bin/Debug)

# Boost configuration
set(Boost_USE_STATIC_LIBS OFF)
set(Boost_USE_MULTITHREADED ON)
set(Boost_USE_STATIC_RUNTIME OFF)

# Use Conan-provided Boost
function(add_boost_lib target)
    # Disable MSVC auto-linking
    target_compile_definitions(${target} PUBLIC -DBOOST_ALL_NO_LIB)

    # Boost from Conan (BoostConfig.cmake)
    find_package(boost CONFIG REQUIRED)

    # Link components provided by Conan
    target_link_libraries(${target} PUBLIC
        boost::boost
    )

    # Debug print for verification
    message(STATUS "Boost include dirs (Conan): ${boost_INCLUDE_DIRS}")
    message(STATUS "Boost lib dirs (Conan): ${boost_LIB_DIRS}")
endfunction()

# Set MSVC options and fix default WIN32 libs
function(set_build_system_option target)
    if (WIN32)
        set(CMAKE_CXX_STANDARD_LIBRARIES "ws2_32.lib" PARENT_SCOPE)
    endif()

    if(MSVC)
        target_compile_options(${target} PRIVATE /W3 /WX-)
    else()
        target_compile_options(${target} PRIVATE -W3 -Wextra -pedantic)
    endif()
endfunction()
