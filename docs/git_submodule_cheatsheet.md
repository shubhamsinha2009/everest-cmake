# 📚 Git Submodules: The "Umbrella" Cheatsheet

Your **Umbrella Workspace** uses Git Submodules to track different EVerest components as separate repositories while keeping them in one place. Here are the 4 essential workflows you'll use daily.

---

## 1. Onboarding new machines
If you or a teammate clone the repo from scratch:
```bash
# Clone with all components at once
git clone --recursive <repo-url>

# OR if you already cloned without submodules:
git submodule update --init --recursive
```

---

## 2. Pulling updates from others
When someone else updates a submodule pointer in the main repo:
```bash
git pull origin master
git submodule update --init --recursive
```
> [!IMPORTANT]
> Always run `git submodule update` after a `git pull` to ensure your local folders match the new "Umbrella" state.

---

## 3. Developing inside a Submodule
If you want to edit code in `everest-core`, for example:
1. **Enter the submodule**: `cd everest-core`
2. **Checkout a branch**: `git checkout master` (Submodules often start at a "detached HEAD")
3. **Make your changes**: Edit, `git add`, `git commit`, `git push origin master`
4. **Update the Umbrella**:
   ```bash
   cd ..         # Go back to workspace root (one level up now!)
   git add everest-core
   git commit -m "chore: update everest-core to latest commit"
   git push origin master
   ```

---

## 4. Special Case: `minievse`
Unlike the EVerest core components, **`minievse` is a regular folder**, not a submodule. You can stage and commit its files directly to the root repository.

---

## 4. Keeping everything up-to-date
To pull the latest changes for **all** submodules from their respective origins:
```bash
git submodule update --remote --merge
```

---

## 🛠️ Summary Checklist
- [ ] **Root Commit**: You are committing a "Pointer" (a specific commit hash).
- [ ] **Submodule Commit**: You are committing actual code changes.
- [ ] **Cleanliness**: Never add files from `sysroot/` or `build/` to the repo (already handled by `.gitignore`).

**Pro Tip**: If you get "stuck" or submodule folders look empty, run `git submodule update --init --force` to reset them to the known-good state.
