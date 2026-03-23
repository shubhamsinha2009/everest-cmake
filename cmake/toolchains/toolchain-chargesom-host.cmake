set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR aarch64)

# Define the sysroot path (support both container and host environments)
if(EXISTS "/workspace/sysroot/chargesom")
    set(CMAKE_SYSROOT "/workspace/sysroot/chargesom")
else()
    get_filename_component(PROJECT_ROOT "${CMAKE_CURRENT_LIST_DIR}/../.." ABSOLUTE)
    set(CMAKE_SYSROOT "${PROJECT_ROOT}/sysroot/chargesom")
endif()

if(EXISTS ${CMAKE_SYSROOT} AND IS_DIRECTORY ${CMAKE_SYSROOT})
  message(STATUS "Using Charge SOM Sysroot at: ${CMAKE_SYSROOT}")
  
  set(CMAKE_C_COMPILER /usr/bin/aarch64-linux-gnu-gcc)
  set(CMAKE_CXX_COMPILER /usr/bin/aarch64-linux-gnu-g++)
  
  set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} " CACHE STRING "" FORCE )
  set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} " CACHE STRING "" FORCE )
else()
  message(FATAL_ERROR "ERROR: SYSROOT '${CMAKE_SYSROOT}' not found!!! Please run setup-sysroot.sh first.")
endif()

if(CMAKE_BUILD_TYPE MATCHES Debug)
    message("Enabling Debug build")
    set(CMAKE_CXX_FLAGS_DEBUG "-g")
else()
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -Os")
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -Os")
    set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -s")
endif()

set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -L${CMAKE_SYSROOT}/usr/lib")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -L${CMAKE_SYSROOT}/usr/lib")

set(ENV{PKG_CONFIG_PATH} "${CMAKE_SYSROOT}/usr/lib/pkgconfig:$ENV{PKG_CONFIG_PATH}")

set(NODEJS_INCLUDE_DIR /usr/include/node)

set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE BOTH)

# Force FindPython3 to use the host Python 3.11 for build-time tools (virtualenv)
# This avoids it getting confused by the sysroot version (3.10)
# ONLY apply this on host; in container, we want standard environment detection.
if(NOT EXISTS "/.dockerenv" AND NOT EXISTS "/run/.containerenv")
    set(Python3_EXECUTABLE "/usr/bin/python3")
    set(Python3_INCLUDE_DIR "/usr/include/python3.11")
    set(Python3_LIBRARY "/usr/lib/aarch64-linux-gnu/libpython3.11.so")
    set(Python3_LIBRARIES "${Python3_LIBRARY}")
    set(Python3_INCLUDE_DIRS "/usr/include" "/usr/include/python3.11" "/usr/include/aarch64-linux-gnu/python3.11")

    set(Python3_Development_FOUND TRUE)
    set(Python3_Development.Module_FOUND TRUE)
    set(Python3_Development.Embed_FOUND TRUE)

    set(Python3_FIND_STRATEGY LOCATION)
    set(Python3_FIND_REGISTRY NEVER)
    set(Python3_FIND_VIRTUALENV STANDARD)
    set(Python3_ROOT_DIR /usr)
endif()

# Charge SOM Official Install Paths
set(CMAKE_INSTALL_PREFIX "/usr" CACHE PATH "Install Prefix")
set(CMAKE_INSTALL_BINDIR "bin" CACHE PATH "Install Bindir")
set(CMAKE_INSTALL_SBINDIR "sbin" CACHE PATH "Install Sbindir")
set(CMAKE_INSTALL_LIBEXECDIR "libexec" CACHE PATH "Install Libexecdir")
set(CMAKE_INSTALL_SYSCONFDIR "/etc" CACHE PATH "Install Sysconfdir")
set(CMAKE_INSTALL_SHAREDSTATEDIR "/var/share" CACHE PATH "Install Sharedstatedir")
set(CMAKE_INSTALL_LOCALSTATEDIR "/var" CACHE PATH "Install Localstatedir")
set(CMAKE_INSTALL_LIBDIR "lib" CACHE PATH "Install Libdir")
