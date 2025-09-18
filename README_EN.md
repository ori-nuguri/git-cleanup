# Git Cleanup

> Automated local Git branch cleanup tool

## Overview

Automation script to clean up local Git branches that are no longer needed, solving the issue of accumulating stale branches.

**Problem:**
- Local branches remain after being deleted on remote (`[origin/branch: gone]`)
- Experimental local branches keep accumulating
- `git branch -a` output becomes cluttered

**Solution:**
- `git cleanup-preview`: Preview branches to be deleted
- `git cleanup`: Actually delete the branches

## Installation

```bash
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/git-cleanup/main/install.sh | bash
```

Manual installation:
```bash
# Preview command
git config --global alias.cleanup-preview '!f() { \
    echo "Branches to be deleted:"; \
    git fetch -p; \
    git branch -vv | awk "(!/\\\[/ || /: gone]/) && !/^\\*? *(main|dev|develop|master|release\\/dev) / {print \"  - \" \\$1}"; \
}; f'

# Cleanup command
git config --global alias.cleanup '!f() { \
    echo "🧹 Starting branch cleanup..."; \
    git fetch -p; \
    BRANCHES=$(git branch -vv | awk "(!/\\\[/ || /: gone]/) && !/^\\*? *(main|dev|develop|master|release\\/dev) / {print \\$1}"); \
    if [ -z "$BRANCHES" ]; then \
        echo "✅ No branches to delete"; \
    else \
        echo "🗑️  Deleting branches:"; \
        echo "$BRANCHES" | sed "s/^/  - /"; \
        echo "$BRANCHES" | xargs -r git branch -D; \
        echo "✅ Cleanup completed!"; \
    fi; \
}; f'
```

## Usage

```bash
# 1. Check what will be deleted
$ git cleanup-preview
Branches to be deleted:
  - feature/old-feature
  - experiment/test

# 2. Actually delete
$ git cleanup
🧹 Starting branch cleanup...
🗑️  Deleting branches:
  - feature/old-feature
  - experiment/test
Deleted branch feature/old-feature (was abc1234).
Deleted branch experiment/test (was def5678).
✅ Cleanup completed!
```

## Deletion Rules

**Protected branches (never deleted):**
- `main`, `develop`, `dev`, `master`, `release/dev`
- Currently checked out branch

**Deletion targets:**
- Branches deleted on remote (`[origin/branch: gone]` in `git branch -vv`)
- Local branches with no remote tracking

## Uninstallation

```bash
# Automated removal
curl -sSL https://raw.githubusercontent.com/YOUR_USERNAME/git-cleanup/main/uninstall.sh | bash

# Manual removal
git config --global --unset alias.cleanup
git config --global --unset alias.cleanup-preview
```

## Customization

Adding protected branches:
```bash
# Add branch names to awk pattern
# Original: *(main|dev|develop|master|release\\/dev)
# Modified: *(main|dev|develop|master|release\\/dev|staging|qa)
```

Direct function usage:
```bash
source scripts/cleanup-commands.sh
git-cleanup-preview
git-cleanup
```