# EVerest Umbrella Workspace

A centralized development environment for EV charger hardware software.

## 📁 Repository Map
- **`.devcontainer/`**: Centralized dev environment config.
- **`minievse/`**: Your main project (MiniEVSE).
- **`everest-core/`**: The EVerest framework (Submodule).
- **`everest-chargebyte/`**: Hardware drivers (Submodule).
- **`everest-cmake/`**: Common CMake macros (Submodule).
- **`CMakeLists.txt`**: Top-level build orchestration.

---

## 🚀 Getting Started

1.  **Open in VS Code**: Open this root folder.
2.  **Start Container**: VS Code should detect the dev container and request to rebuild/reopen.
3.  **Cross-Compile**: Use the top-level `CMakeLists.txt` and the `toolchain-chargesom.cmake`. 

> [!TIP]
> **To switch architectures**: Use the helper `build.sh` script to manage separate build directories for your laptop vs. the hardware.

---

## 🛠️ Development Tasks

- **Build for Laptop (x86)**:
  `./ev build native` (uses `build-host` or `build-container`)
- **Build for Charge-SOM (aarch64)**:
  `./ev build chargesom` (uses `build-chargesom-host` or `build-chargesom-container`)

---

## ⚠️ Important Note
This workspace uses **Git Submodules**. If you ever lose a folder's content, run:
`git submodule update --init --recursive`
