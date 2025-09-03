#!/bin/bash

# Root directory to clean
ROOT_DIR="$(pwd)"
DELETE_MODE=false
CLEAR_DB=false
SUBFOLDERS_TO_CLEAN=("system-metrics")

function usage() {
  echo "Usage: $0 [<subfolder1> <subfolder2> ...] [--delete] [--quick] [--db]"
  echo "Options:"
  echo "  --delete   Actually delete files (default is dry run)"
  exit 1
}

# Parse arguments
for arg in "$@"; do
  case "$arg" in
    --delete)
      DELETE_MODE=true
      ;;
    -*)
      echo "Unknown option: $arg"
      usage
      ;;
    *)
      SUBFOLDERS_TO_CLEAN+=("$arg")
      ;;
  esac
done

# If no subfolders and no --db, print usage
if [ ${#SUBFOLDERS_TO_CLEAN[@]} -eq 0 ] && [ "$CLEAR_DB" = false ]; then
  usage
fi

# Convert root dir to absolute path
ROOT_DIR_ABS=$(realpath "$ROOT_DIR")

declare -A PRESERVE_MAP=()

# Find all .gitignore dirs under ROOT_DIR
GITIGNORE_DIRS=$(find "$ROOT_DIR_ABS" -name ".gitignore" -exec dirname {} \; | sort -u)

# Build preserve map: all .gitignore dirs + their parents up to ROOT_DIR
for dir in $GITIGNORE_DIRS; do
  current_dir=$(realpath "$dir")
  while [[ "$current_dir" != "$ROOT_DIR_ABS" && -z "${PRESERVE_MAP[$current_dir]}" ]]; do
    PRESERVE_MAP["$current_dir"]=1
    current_dir=$(dirname "$current_dir")
  done
  PRESERVE_MAP["$ROOT_DIR_ABS"]=1
done

# Debug: print preserve dirs
echo "Preserve dirs collected in PRESERVE_MAP:"
for key in "${!PRESERVE_MAP[@]}"; do
  echo "$key"
done

# Function to clean a given subfolder under ROOT_DIR
clean_subfolder() {
  local subfolder=$1
  local target_path="$ROOT_DIR_ABS/$subfolder"

  if [ ! -d "$target_path" ]; then
    echo "Folder does not exist: $target_path"
    return
  fi

  echo -e "\nCleaning subfolder: $target_path"

  # Find all directories under target_path, sorted descending depth (children first)
  ALL_DIRS=$(find "$target_path" -type d ! -path "*/.*" | sort -r)

  for dir in $ALL_DIRS; do
    dir_abs=$(realpath "$dir")

    if [[ -z "${PRESERVE_MAP[$dir_abs]}" ]]; then
      echo "Deleting entire directory: $dir_abs"
      if [ "$DELETE_MODE" = true ]; then
        rm -rf "$dir_abs"
        echo "Deleted: $dir_abs"
      fi
    else
      echo "Preserving directory: $dir_abs"
      # Delete all files except .gitignore directly inside this directory
      FILES_TO_DELETE=$(find "$dir_abs" -maxdepth 1 -type f ! -name ".gitignore")
      if [ -n "$FILES_TO_DELETE" ]; then
        echo "Deleting files in $dir_abs:"
        echo "$FILES_TO_DELETE"
        if [ "$DELETE_MODE" = true ]; then
          echo "$FILES_TO_DELETE" | xargs -d '\n' rm -f --
          echo "Deleted files in $dir_abs"
        fi
      else
        echo "No files to delete in $dir_abs"
      fi
    fi
  done
}

# Clean specified subfolders
for subfolder in "${SUBFOLDERS_TO_CLEAN[@]}"; do
  clean_subfolder "$subfolder"
done