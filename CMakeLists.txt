cmake_minimum_required(VERSION 3.14)
project(EverestUmbrellaWorkspace)

# Set common EVerest configuration if needed
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Provide path to everest-cmake which is now in the root directory
set(everest-cmake_DIR "${CMAKE_SOURCE_DIR}/everest-cmake" CACHE PATH "Path to everest-cmake")

# Force internal build virtual environments into the build directory
# This keeps the workspace root clean of build artifacts.
set(everest-core_PYTHON_VENV_PATH "${CMAKE_BINARY_DIR}/venv" CACHE PATH "Internal build venv")

# Add all repositories as subdirectories
add_subdirectory(everest-core)
add_subdirectory(everest-chargebyte)
add_subdirectory(minievse)
