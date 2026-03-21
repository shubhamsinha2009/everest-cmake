# EVerest Hybrid Workflow Guide

This workspace is optimized for a **Hybrid Development Strategy**, allowing you to switch seamlessly between a **Docker Dev Container** (for reproducibility) and your **Local Host** (for speed).

---

## 🚀 The Unified CLI: [./ev](file:///home/shubhamsinha2009/charging/everest-workspace/ev)

We have consolidated all workspace operations into a single, professional CLI tool. You no longer need to manage fragmented shell scripts.

### 1. Initial Setup
To set up both your host and container environments in one go:
```bash
./ev setup all
```

### 2. Standard Development (Dev Container)
1.  Open the workspace in VS Code.
2.  Choose **"Reopen in Container"**.
3.  Run builds using the integrated tasks or via the terminal:
    ```bash
    ./ev build all               # Native container build
    ./ev build all chargesom     # Cross-compile for Charge SOM
    ```

### 3. High-Performance Development (Local Host)
1.  Activate your local environment:
    ```bash
    source .venv-host/bin/activate
    ```
2.  Run builds natively on your host:
    ```bash
    ./ev build all
    ```

---

## 🛠️ CLI Command Reference

| Command | Purpose |
| :--- | :--- |
| `./ev setup all` | Initializes BOTH host and container environments. |
| `./ev setup host` | Sets up the local Python virtual environment and tools. |
| `./ev setup container`| Triggers the container-side sysroot and tool setup. |
| `./ev build <target>` | Builds the specified target (default: `all`). |
| `./ev build <target> <platform>` | Builds for a specific platform (e.g., `chargesom`). |
| `./ev configure <platform>` | Runs CMake configuration for the target platform. |
| `./ev status` | Displays environment, root paths, and version info. |

---

## 📂 Architecture Overview
All internal logic is abstracted in the `tools/ev-core/` directory:
- `local/`: Host-specific scripts.
- `container/`: Docker-specific scripts (sysroot, symlinks).
- `common/`: Shared environment and logging libraries.

---

## ❓ Troubleshooting
- **Permissions**: If a script fails, ensure it is executable: `chmod +x ev`.
- **Command Not Found**: Ensure you have `cmake`, `python3`, and `docker-compose` installed on your host.
- **Sysroot Missing**: Run `./ev setup container` to force a firmware re-download/extraction.
