#!/usr/bin/env bash

set -euo pipefail

PET_ID="blue-whale-maid-normal"
PET_SIZE=224
SELECT_PET=1

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --size <80-224>  Set the floating pet width. Default: 224.
  --no-select      Install files only; do not change Codex config.
  -h, --help       Show this help.

Environment:
  CODEX_PET_INSTALL_ROOT  Override the Codex data root, mainly for testing.
  CODEX_HOME              Used when CODEX_PET_INSTALL_ROOT is not set.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --size)
      [[ $# -ge 2 ]] || { echo "error: --size requires a value" >&2; exit 2; }
      PET_SIZE="$2"
      shift 2
      ;;
    --no-select)
      SELECT_PET=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "error: unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! [[ "$PET_SIZE" =~ ^[0-9]+$ ]] || (( PET_SIZE < 80 || PET_SIZE > 224 )); then
  echo "error: --size must be an integer between 80 and 224" >&2
  exit 2
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ATLAS_SOURCE="$SCRIPT_DIR/spritesheet.png"
MANIFEST_SOURCE="$SCRIPT_DIR/pet.json"

[[ -f "$ATLAS_SOURCE" ]] || { echo "error: spritesheet not found: $ATLAS_SOURCE" >&2; exit 1; }
[[ -f "$MANIFEST_SOURCE" ]] || { echo "error: manifest not found: $MANIFEST_SOURCE" >&2; exit 1; }

if [[ -n "${CODEX_PET_INSTALL_ROOT:-}" ]]; then
  CODEX_ROOT="$CODEX_PET_INSTALL_ROOT"
elif [[ -n "${CODEX_HOME:-}" ]]; then
  CODEX_ROOT="$CODEX_HOME"
else
  CODEX_ROOT="$HOME/.codex"
fi

PET_DIR="$CODEX_ROOT/pets/$PET_ID"
CONFIG_FILE="$CODEX_ROOT/config.toml"

mkdir -p "$PET_DIR"
cp "$ATLAS_SOURCE" "$PET_DIR/spritesheet.png"
cp "$MANIFEST_SOURCE" "$PET_DIR/pet.json"

update_desktop_setting() {
  local file="$1"
  local key="$2"
  local value="$3"
  local temp_file

  temp_file="$(mktemp "${TMPDIR:-/tmp}/blue-whale-maid-normal-config.XXXXXX")"

  awk -v key="$key" -v value="$value" '
    BEGIN {
      in_desktop = 0
      found_desktop = 0
      written = 0
    }
    function write_setting() {
      if (in_desktop && !written) {
        print key " = " value
        written = 1
      }
    }
    /^\[[^]]+\][[:space:]]*$/ {
      if (in_desktop) {
        write_setting()
      }
      in_desktop = ($0 == "[desktop]")
      if (in_desktop) {
        found_desktop = 1
      }
      print
      next
    }
    {
      if (in_desktop && $0 ~ "^[[:space:]]*" key "[[:space:]]*=") {
        if (!written) {
          print key " = " value
          written = 1
        }
        next
      }
      print
    }
    END {
      if (in_desktop) {
        write_setting()
      }
      if (!found_desktop) {
        if (NR > 0) {
          print ""
        }
        print "[desktop]"
        print key " = " value
      }
    }
  ' "$file" > "$temp_file"

  mv "$temp_file" "$file"
}

if (( SELECT_PET == 1 )); then
  mkdir -p "$CODEX_ROOT"
  if [[ -f "$CONFIG_FILE" ]]; then
    BACKUP_FILE="$CONFIG_FILE.backup.$(date +%Y%m%d%H%M%S)"
    cp "$CONFIG_FILE" "$BACKUP_FILE"
    echo "Backed up Codex config: $BACKUP_FILE"
  else
    : > "$CONFIG_FILE"
  fi

  update_desktop_setting "$CONFIG_FILE" "selected-avatar-id" '"custom:blue-whale-maid-normal"'
  update_desktop_setting "$CONFIG_FILE" "avatar-overlay-mascot-width-px" "$PET_SIZE"
fi

echo "Installed Codex pet: $PET_DIR"
if (( SELECT_PET == 1 )); then
  echo "Selected pet: custom:$PET_ID"
  echo "Floating pet width: ${PET_SIZE}px"
fi
echo "Fully quit and reopen ChatGPT/Codex to refresh the pet renderer."
