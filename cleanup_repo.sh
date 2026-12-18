#!/usr/bin/env bash
# Phase 1 cleanup for CMPE_413_VLSI_Cache_Project
# Stops Git from tracking generated/duplicate files. Nothing is deleted from
# your disk: files stay in your working folder, they just leave version control.
#
# Usage (from the repo root):
#   ./cleanup_repo.sh          dry run: shows what would change
#   ./cleanup_repo.sh --apply  untrack the files, update .gitignore, stage it all
set -euo pipefail

APPLY=0; [ "${1:-}" = "--apply" ] && APPLY=1
cd "$(git rev-parse --show-toplevel)"

# Paths to stop tracking (globs are expanded by git, not the shell)
UNTRACK=(
  # simulator output
  '*.wdb' 'xsim.dir'
  # packaged copies of the library: attach to a GitHub Release instead
  'cmpe_413_cache_project.tar.gz' 'project_sub1.tar.gz'
  # Cadence session / tool state
  '.QRC.run' '.qrc.Last.state' '.preRcx.Last.State' 'casLog' 'extview.trp'
  'netalias.info' '.tmp_*' 'CheckAndUpdateLogs'
  # LVS run databases (the .LOG/.OUT/.spi/.cdl/.gds.gz results stay tracked)
  'lvs/*/svdb/*' 'lvs/*/ihnl/*'
)

IGNORE_BLOCK='
# --- added by cleanup_repo.sh ---
*.tar.gz
.tmp_*/
.QRC.run
.qrc.Last.state
.preRcx.Last.State
casLog
extview.trp
netalias.info
CheckAndUpdateLogs/
lvs/*/svdb/
lvs/*/ihnl/
'

echo "Tracked files before: $(git ls-files | wc -l)"
echo
for p in "${UNTRACK[@]}"; do
  n=$(git ls-files -- "$p" | wc -l)
  [ "$n" -gt 0 ] && printf '  %5d files  %s\n' "$n" "$p"
done
echo

if [ "$APPLY" -eq 0 ]; then
  echo "Dry run only. Re-run with --apply to make the change."
  exit 0
fi

for p in "${UNTRACK[@]}"; do
  git rm -r -q --cached --ignore-unmatch -- "$p"
done

# append ignore rules once, keeping the file's existing line endings readable
grep -q 'added by cleanup_repo.sh' .gitignore || printf '%s' "$IGNORE_BLOCK" >> .gitignore
git add .gitignore

echo "Tracked files after:  $(git ls-files | wc -l)"
echo "Review with 'git status', then commit:"
echo "  git commit -m 'Stop tracking generated and duplicate artifacts'"
