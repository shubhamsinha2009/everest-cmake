# Beginner's Guide to Git Submodules

## 📦 What is a Git Submodule?
A submodule is just a "repository link" inside another repository. 

For your EVerest project, it means your **Umbrella Workspace** tracks the *version* of `everest-core` and other components as submodules, while keeping your main `minievse` project as a direct folder.

---

## ✅ Pros and Cons

| **Pros** | **Cons** |
| :--- | :--- |
| **Atomic Commits**: Link specific versions. | **Extra Steps**: Need `git submodule update`. |
| **Hybrid Power**: Mix folders and submodules. | **Detached HEAD**: Confusing for beginners. |
| **Onboarding**: "Zero to Dev" in 1 minute. |  |

---

## 🛠️ Common Commands

- **Update everything**: `git submodule update --init --recursive`
- **When cloning for the first time**: `git clone --recursive <URL>`
- **Switching branches**: Inside a submodule (e.g., `everest-core`), you can use `git checkout master` just like usual.
