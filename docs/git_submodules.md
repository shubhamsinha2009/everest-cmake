# Beginner's Guide to Git Submodules

## 📦 What is a Git Submodule?
A submodule is just a "repository link" inside another repository. 

For your EVerest project, it means your **Umbrella Workspace** tracks the *version* of `everest-core` and `minievse` that you are using, without cluttering the main project with thousands of files.

---

## ✅ Pros and Cons

| **Pros** | **Cons** |
| :--- | :--- |
| **Atomic Commits**: Link specific versions. | **Extra Steps**: Need `git submodule update`. |
| **No Duplication**: One build for all repos. | **Detached HEAD**: Confusing for beginners. |
| **Onboarding**: "Zero to Dev" in 1 minute. |  |

---

## 🛠️ Common Commands

- **Update everything**: `git submodule update --init --recursive`
- **When cloning for the first time**: `git clone --recursive <URL>`
- **Switching branches**: Inside a repo (`repos/minievse`), you can use `git checkout main` just like usual.
