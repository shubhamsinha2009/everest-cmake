# EVerest Development Setup Guide

## 💻 Recommended for Chromebook Users

Building EVerest (and eventually Yocto) is **too heavy** for local Chromebook hardware. 

### Recommended Workflow: "The Thin Client"
Instead of building locally, use your Chromebook as a **Thin Client** to a more powerful server.

#### 1. DevPod on Chromebook
- Enable **Linux Environment** (Crostini) in Settings.
- Install the **Linux (.deb)** version of DevPod.
- Connect to your **Remote Build Server** via SSH.

#### 2. VS Code Tunnels (No Install)
- Run `./code tunnel` on your build server.
- Go to `vscode.dev` on your Chromebook.
- Connect to your tunnel—this provides a zero-lag experience.

---

## 🚀 General Setup: DevPod

1.  **Install DevPod**: [devpod.sh](https://devpod.sh/).
2.  **Add a Provider**: (Docker for local, SSH for remote, or AWS/Cloud).
3.  **Create Workspace**: Point it at your root `everest-workspace` repo.

---

## 🛡️ Start-over Proof & Self-Healing Setup

The infrastructure is now "start-over proof." If you recreate your container or delete your sysroot, the system will automatically heal itself.

### Self-Healing Features:
- **Automatic Relocation**: `./ev setup container` now automatically moves the sysroot to `/opt/everest` to ensure CMake policy compliance.
- **Auto-Fixing Symlinks**: The `fix-symlinks.sh` script now automatically restores critical linker symlinks like `librt.so` using correct relative paths.
- **Permission Management**: The setup script handles all `sudo` operations and performs a recursive `chown` so the sysroot is immediately ready for development.

### Verified Workflow:
1.  **Clean State**: `sudo rm -rf /opt/everest/sysroot`
2.  **Self-Heal**: `./ev setup container` (downloads and fixes everything)
3.  **Build**: `./ev configure chargesom` (successful configuration)

---

## ☁️ GitHub Codespaces

1.  Push this entire `everest-workspace` project to GitHub.
2.  Open it in a **Codespace**.
3.  The multi-repo structure is already handled because of the submodules we created!

---

## 💡 Summary: Can it run "Anywhere"?
**Yes.** Any platform that supports **Docker Compose** and **Dev Containers** (DevPod, Codespaces, Gitpod, Remote-SSH) can run this environment.
