# Git Submodule Management in VS Code

Managing Git submodules can be complex, but VS Code provide many native features and automation settings to simplify the process.

## 1. Native VS Code Features

### Source Control View
- **Nested Repositories**: VS Code detects submodules automatically. They appear as separate entries in the **Source Control (Ctrl+Shift+G)** view.
- **Stage/Commit**: You can stage and commit changes in submodules just like in the main repository.
- **Pull/Push**: Each submodule has its own sync actions.

### Status Bar
- Click the **branch name** in the status bar to switch branches for the currently selected repository (or submodule).

---

## 2. Recommended VS Code Settings

Add these to your `.vscode/settings.json` to automate common tasks:

```json
{
  "git.autofetch": true,
  "git.recurseSubmodules": true,
  "git.enableSmartCommit": true,
  "git.confirmSync": false
}
```

- **`git.recurseSubmodules`**: Automatically initializes and updates submodules during `git checkout` or `git pull`.
- **`git.autofetch`**: Periodic fetches for both main repo and submodules.

---

## 3. Persistent Git Automation (Terminal)

To make Git inherently aware of submodules across all commands, run these in your terminal:

### Always update submodules on checkout/pull
```bash
git config --global submodule.recurse true
```

### Show submodule status in `git status`
```bash
git config --global status.submoduleSummary true
```

### Speed up submodule cloning (parallel jobs)
```bash
git config --global submodule.fetchJobs 4
```

---

## 4. Common Workflows

### Initial Setup
If you just cloned a repo:
```bash
git submodule update --init --recursive
```

### Updating All Submodules
```bash
git submodule update --remote --recursive
```

### Committing Changes
1. Go into the submodule, commit, and push.
2. Go to the parent repo, stage the submodule change, and commit.

> [!WARNING]
> **Detached HEAD**: Git submodules often land in a "detached HEAD" state. If you plan to make changes, remember to `git checkout main` (or your target branch) inside the submodule first.
