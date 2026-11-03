#!/bin/bash
# ==============================================================================
# Cadence Virtuoso & Git All-In-One Workflow Manager
# Course: CMPE 413 - VLSI Design
# Usage:  ./project.sh [OPTION] [ARGUMENTS]
# ==============================================================================

# USER CONFIGURATION (Customize these paths per account if needed)
SRC_SETUP_DIR="${SRC_SETUP_DIR:-$HOME/413/cadence/cadence_setup}"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GIT_REMOTE="${GIT_REMOTE:-origin}"
GIT_BRANCH="${GIT_BRANCH:-main}"

# 1. Display Help & README
show_help() {
cat << EOF
======================================================================
CMPE 413 - Cadence & Git Workflow Manager (README)
======================================================================
USAGE:
  ./cadence.sh [OPTION] [ARGUMENTS]

OPTIONS:
  -s,  --sync           Pull latest updates AND launch Cadence Virtuoso.
  -c,  --push "msg"     Stage all changes, commit with "msg", and push to GitHub.
  -p,  --pull           Pull latest changes from GitHub ($GIT_REMOTE/$GIT_BRANCH).
  -st, --status         Show current Git workspace status.
  -cl, --clean          Check and remove leftover Cadence lock files (*.cdslck).
  -l,  --launch         Launch Cadence Virtuoso directly.
  -h,  --help           Display this help documentation.

EXAMPLES:
  1. Start session (Sync updates & open Virtuoso):
     ./cadence.sh --sync

  2. Save and push your work when done:
     ./cadence.sh --push "Completed decoder_2_4 schematic and symbol"

  3. Check repository status:
     ./cadence.sh --status

CONFIGURING USER PATHS:
  Edit variables at the top of 'cadence.sh' if your GL paths differ:
    - SRC_SETUP_DIR : Baseline setup templates folder.
    - PROJECT_DIR   : Auto-detected (repo root).
    - GIT_REMOTE    : Git remote (default: 'origin').
    - GIT_BRANCH    : Git branch (default: 'main').
======================================================================
EOF
exit 0
}

# 2. Check and Setup Cadence Environment Files
check_env() {
  echo "----------------------------------------------------------------------"
  echo "[Env Check] Verifying Cadence setup files in: $PROJECT_DIR"
  cd "$PROJECT_DIR" || { echo "❌ Cannot access $PROJECT_DIR"; exit 1; }

  for file in cds.lib hdl.var launch_cadence_xrun.sh launch_cadence_virtuoso.sh; do
    if [ ! -f "$PROJECT_DIR/$file" ]; then
      if [ -f "$SRC_SETUP_DIR/$file" ]; then
        cp "$SRC_SETUP_DIR/$file" "$PROJECT_DIR/"
        echo "✔ Copied missing setup file: $file"
      else
        echo "⚠️ WARNING: $file not found in repo or setup folder ($SRC_SETUP_DIR)"
      fi
    fi
  done

  # Ensure executable permissions
  chmod +x "$PROJECT_DIR/launch_cadence_xrun.sh" 2>/dev/null
  chmod +x "$PROJECT_DIR/launch_cadence_virtuoso.sh" 2>/dev/null
}

# 3. Clean Stale Cadence Lock Files
clean_locks() {
  echo "----------------------------------------------------------------------"
  echo "[Lock Check] Scanning for stale Cadence lock files (*.cdslck)..."
  LOCK_FILES=$(find "$PROJECT_DIR" -name "*.cdslck*" 2>/dev/null)

  if [ -n "$LOCK_FILES" ]; then
    echo "Found lock files from a previous Virtuoso session:"
    echo "$LOCK_FILES"
    read -p "Do you want to remove these lock files? (y/N): " choice
    case "$choice" in
      y|Y )
        find "$PROJECT_DIR" -name "*.cdslck*" -delete
        echo "✔ Stale lock files removed."
        ;;
      * )
        echo "Skipped lock file removal."
        ;;
    esac
  else
    echo "✔ No lock files detected."
  fi
}

# 4. Git Pull Operation
do_pull() {
  echo "----------------------------------------------------------------------"
  echo "[Git Pull] Pulling updates from $GIT_REMOTE / $GIT_BRANCH..."
  git pull "$GIT_REMOTE" "$GIT_BRANCH"
  if [ $? -eq 0 ]; then
    echo "✔ Repository successfully updated."
  else
    echo "⚠️ WARNING: Git pull encountered conflicts or uncommitted changes."
    echo "   Run './cadence.sh --status' to inspect modified files."
  fi
}

# 5. Git Push Operation (Stage -> Commit -> Push)
do_push() {
  local msg="$1"
  if [ -z "$msg" ]; then
    echo "----------------------------------------------------------------------"
    read -p "Enter commit message: " msg
  fi

  if [ -z "$msg" ]; then
    echo "❌ Error: Commit message cannot be empty. Push aborted."
    exit 1
  fi

  echo "----------------------------------------------------------------------"
  echo "[Git Push] Staging changes..."
  git add .

  echo "[Git Status Preview]:"
  git status --short

  echo "[Git Commit] Committing: '$msg'..."
  git commit -m "$msg"

  echo "[Git Push] Pushing to $GIT_REMOTE / $GIT_BRANCH..."
  git push "$GIT_REMOTE" "$GIT_BRANCH"

  if [ $? -eq 0 ]; then
    echo "✔ Changes successfully pushed to GitHub!"
  else
    echo "❌ Error: Git push failed. Run './cadence.sh --status' to debug."
  fi
}

# 6. Git Status Check
do_status() {
  echo "----------------------------------------------------------------------"
  echo "[Git Status] Current workspace state ($GIT_REMOTE / $GIT_BRANCH):"
  git status
}

# 7. Launch Cadence Virtuoso
launch_virtuoso() {
  echo "----------------------------------------------------------------------"
  echo "[Virtuoso] Launching Cadence Virtuoso..."
  if [ -x "$PROJECT_DIR/launch_cadence_virtuoso.sh" ]; then
    ./launch_cadence_virtuoso.sh &
  else
    echo "❌ Error: 'launch_cadence_virtuoso.sh' not found or not executable."
  fi
}

# MAIN CONTROLLER / CLI PARSER
case "$1" in
  -h|--help)
    show_help
    ;;
  -s|--sync)
    check_env
    clean_locks
    do_pull
    launch_virtuoso
    ;;
  -c|--push)
    check_env
    do_push "$2"
    ;;
  -p|--pull)
    check_env
    clean_locks
    do_pull
    ;;
  -st|--status)
    do_status
    ;;
  -cl|--clean)
    clean_locks
    ;;
  -l|--launch)
    check_env
    clean_locks
    launch_virtuoso
    ;;
  "")
    echo "======================================================================"
    echo " CMPE 413 - Cadence & Git Workflow Manager "
    echo "======================================================================"
    check_env
    clean_locks
    do_pull
    echo "----------------------------------------------------------------------"
    echo "Ready! Quick Commands:"
    echo "  ./cadence.sh --sync                 -> Pull updates & open Virtuoso"
    echo "  ./cadence.sh --push \"commit msg\"    -> Save & push your work"
    echo "  ./cadence.sh --help                 -> View full README"
    echo "======================================================================"
    ;;
  *)
    echo "❌ Invalid option: $1"
    echo "Run './cadence.sh --help' for usage instructions."
    exit 1
    ;;
esac