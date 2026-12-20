# Merge Conflict Resolution

## Overview

A merge conflict was intentionally created while merging two branches containing different changes to the same monitoring description in README.md.

## Branches Involved

- `feature/monitoring-summary-a`
- `feature/monitoring-summary-b`

Both branches were created from the same version of the main branch. Each branch modified the same paragraph in README.md with different wording.

## Conflict Identification

After merging `feature/monitoring-summary-a` into main, an attempt was made to merge `feature/monitoring-summary-b`.

Git detected conflicting changes in README.md and stopped the merge.

## Conflict Resolution

The conflict was resolved manually by combining the useful information from both versions into one description:

"The monitoring system tracks disk, memory and CPU utilization while checking application health. Results are recorded in timestamped entries in logs/monitor.log."

The conflict markers were removed, and the resolved file was staged.

## Commands Used

```bash
git merge --no-ff feature/monitoring-summary-a
git merge feature/monitoring-summary-b
git status
git add README.md
git commit -m "Resolve README monitoring description merge conflict"
```

## Result

The merge conflict was successfully resolved and committed to the main branch. The README now contains one consistent monitoring description, and the Git working tree is clean.
