# EVerest Umbrella Workspace

A centralized development environment for EV charger hardware software.

## 📁 Repository Map
- **`.devcontainer/`**: Centralized dev environment config.
- **`repos/minievse`**: Your main project (MiniEVSE).
- **`repos/everest-core`**: The EVerest framework.
- **`repos/everest-chargebyte`**: Hardware drivers for ChargeSOM.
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
  `cmake -B build-local -S . && cmake --build build-local`
- **Build for Charge-SOM (aarch64)**:
  `cmake -B build-chargesom -S . -DCMAKE_TOOLCHAIN_FILE=.devcontainer/toolchain-chargesom.cmake && cmake --build build-chargesom`

---

## ⚠️ Important Note
This workspace uses **Git Submodules**. If you ever lose a folder's content, run:
`git submodule update --init --recursive`
