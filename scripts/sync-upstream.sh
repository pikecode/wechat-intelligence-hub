#!/usr/bin/env bash
# Run from any directory. Back up committed history before merging upstream.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

push_backup=false
case "${1:-}" in
  "") ;;
  --push-backup) push_backup=true ;;
  -h|--help)
    echo "Usage: bash scripts/sync-upstream.sh [--push-backup]"
    echo "Merge upstream/main into main after creating backup/main-before-upstream-<UTC timestamp>-<commit>."
    echo "--push-backup pushes the backup to origin before merging. main is never pushed."
    exit 0 ;;
  *) echo "Unknown argument: $1" >&2; exit 2 ;;
esac
if [ "$#" -gt 1 ]; then
  echo "Too many arguments." >&2
  exit 2
fi

if [ "$(git branch --show-current)" != main ]; then
  echo "Switch to main before syncing." >&2
  exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "Commit or stash local changes (including untracked files) before syncing." >&2
  exit 1
fi
for state in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-merge rebase-apply; do
  if [ -e "$(git rev-parse --git-path "$state")" ]; then
    echo "Finish or abort the existing Git operation before syncing." >&2
    exit 1
  fi
done
git remote get-url upstream >/dev/null
git fetch --no-tags upstream refs/heads/main:refs/remotes/upstream/main
target="$(git rev-parse refs/remotes/upstream/main)"
if git merge-base --is-ancestor "$target" HEAD; then
  echo "main already contains upstream/main; no merge or backup needed."
  exit 0
fi

backup="backup/main-before-upstream-$(date -u +%Y%m%dT%H%M%SZ)-$(git rev-parse --short HEAD)"
git branch "$backup" HEAD
echo "Backup created: $backup"
if [ "$push_backup" = true ]; then
  git push origin "refs/heads/$backup:refs/heads/$backup"
fi
if ! git merge --no-edit "$target"; then
  echo "Merge stopped. Inspect git status and resolve conflicts, or run git merge --abort." >&2
  echo "Pre-sync history is preserved in $backup" >&2
  exit 1
fi
echo "Sync complete. Review and test before pushing main to origin."
echo "Pre-sync backup: $backup"
