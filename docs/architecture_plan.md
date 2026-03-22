# EVerest Umbrella Architecture Plan

The **Umbrella Workspace** is the cleanest way to manage multi-repo EVerest development.

## 🏗️ Structure
```text
everest-workspace/
├── build-host/                 <-- Native x86 builds (Host)
├── build-chargesom-host/       <-- Cross-compile (Host)
├── build-container/            <-- Native x86 builds (Container)
├── build-chargesom-container/  <-- Cross-compile (Container)
├── .devcontainer/      <-- Centralized environment
├── repos/              <-- Submodule-managed code
│   ├── everest-core
│   ├── minievse
│   └── everest-chargebyte
├── CMakeLists.txt      <-- Top-level orchestration
└── docker-compose.yml  <-- Core MQTT services
```

---

## 🥇 The Winner: Umbrella Architecture
This structure was chosen to provide **isolation**, **performance**, and **reproducibility**. It ensures that your Chromebook, local PC, and Cloud servers all have the **exact same** compiler, libraries, and toolchains.
