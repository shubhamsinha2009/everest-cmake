cmake_minimum_required(VERSION 3.14)
project(EverestUmbrellaWorkspace)

# Set common EVerest configuration if needed
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Provide path to everest-cmake which is now in the root directory
set(everest-cmake_DIR "${CMAKE_SOURCE_DIR}/everest-cmake" CACHE PATH "Path to everest-cmake")
set(CMAKE_MODULE_PATH "${everest-cmake_DIR}" "${everest-cmake_DIR}/cmake" ${CMAKE_MODULE_PATH})

# Manually include CPM to ensure it's available globally for all subprojects
# This fixes the "Unknown command CPMAddPackage" error without touching submodules.
include("${everest-cmake_DIR}/3rd_party/CPM.cmake")

# Generate version information at the root level for ev-cli module loaders
# This ensures that version_information.hpp is placed in the root build folder
include("${everest-cmake_DIR}/version-information.cmake")
evc_generate_version_information()

# Force internal build virtual environments into the build directory
# This keeps the workspace root clean of build artifacts.
set(everest-core_PYTHON_VENV_PATH "${CMAKE_BINARY_DIR}/venv" CACHE PATH "Internal build venv")

# Add all repositories as subdirectories
add_subdirectory(everest-core)
add_subdirectory(everest-chargebyte)
add_subdirectory(minievse)
