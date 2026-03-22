cmake_minimum_required(VERSION 3.14.7)

project(minievse VERSION 0.1 DESCRIPTION "MiniEVSE template project" LANGUAGES CXX C)

find_package(everest-cmake 0.1 REQUIRED COMPONENTS bundling PATHS ../everest-cmake )

# options
option(BUILD_TESTING "Run unit tests" OFF)
option(CMAKE_RUN_CLANG_TIDY "Run clang-tidy" OFF)

# dependencies
if (NOT DISABLE_EDM)
    evc_setup_edm()
else()
    find_package(everest-core)
    find_package(PalSigslot REQUIRED)
endif()

ev_add_project()

# configure clang-tidy if requested
if(CMAKE_RUN_CLANG_TIDY)
    message("Enabling clang-tidy")
    set(CMAKE_CXX_CLANG_TIDY clang-tidy)
endif()

# testing
if(BUILD_TESTING)
    include(CTest)
    set(CMAKE_BUILD_TYPE Debug CACHE STRING "Build type" FORCE)
    evc_include(CodeCoverage)
    append_coverage_compiler_flags()
    add_subdirectory(tests)
endif()
