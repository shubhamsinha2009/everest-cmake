# DevPod Master Guide: Local, Remote & Web

This guide provides a complete, step-by-step roadmap for using the **EVerest Hybrid Workspace** across any environment. Because we use a standardized `.devcontainer` and the `./ev` CLI, your workflow remains identical regardless of where the code is actually running.

---

## 🟢 Phase 1: Local VS Code (Zero-Touch Container)
Use this when you want a clean environment on your own laptop without manual Docker configuration.

1.  **Requirement**: Have Docker and DevPod installed locally.
2.  **Launch**: Run `devpod up .` in your terminal.
3.  **Connection**: DevPod will build the container and automatically open a new VS Code window connected to it.
4.  **Verification**: Open a terminal in VS Code and run `./ev status`. You should see `Env: container`.

---

## 🔵 Phase 2: Remote "Antigravity" (Cloud/SSH)
Use this to offload heavy EVerest builds to a powerful remote server or a high-performance Cloud VM.

1.  **Add Provider**: Tell DevPod where your remote power is.
    -   **SSH**: `devpod provider add ssh --name my-server --ssh-host <IP>`
    -   **Cloud**: `devpod provider add aws` (or GCP/DigitalOcean).
2.  **Launch**: Run `devpod up . --provider my-server`.
3.  **Synchronization**: DevPod will sync your local code to the remote server, build the container *there*, and bridge your local VS Code to it.
4.  **Result**: You type code locally, but the 64-core Cloud machine handles the compilation.

---

## 🟡 Phase 3: GitHub Codespaces (The Web Path)
Use this when you have no local tools installed and want to code entirely in a browser or a hosted container.

1.  **Our Secret Weapon**: Our workspace includes a standard `.devcontainer`.
2.  **The Step**: Go to your GitHub repository and click **Code** -> **Codespaces** -> **Create codespace on main**.
3.  **Automatic Setup**: Because our `devcontainer.json` points to `tools/ev-core/container/setup.sh`, GitHub will automatically:
    -   Install all EVerest dependencies.
    -   Populate the Charge SOM sysroot.
    -   Install the Python toolkit.
4.  **No DevPod Needed**: In this scenario, GitHub acts as the provider, but the experience is 100% the same.

---

## ⌨️ The Cheat Sheet (CLI Master)

| Scenario | Command |
| :--- | :--- |
| **Simple Up** | `devpod up .` |
| **Debug Mode** | `devpod up . --debug` |
| **Remote Server** | `devpod up . --provider <name>` |
| **Clean Restart** | `devpod up . --recreate` |
| **Stop Work** | `devpod stop` |

---

## 🔒 Handling Secrets Anywhere
-   **Local**: Use the `.env` file (copied from `.env.example`).
-   **DevPod Remote**: DevPod CLI will automatically sync your `.env` file to the remote machine.
-   **Codespaces**: Add your secrets (like `GITHUB_TOKEN`) to your **GitHub Settings -> Codespaces Secrets**. 

---

**Regardless of the path you choose, the command is always the same:** 
Run `./ev build all` to compile your EVerest modules.
