#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKUP_CREATED=false

DRY_RUN=false
ONLY_GROUP=""

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Symlink dotfiles from this repository into your home directory.
Existing files are safely moved to ~/.dotfiles-backup/<timestamp> before linking.

Options:
  -n, --dry-run         Show what would be linked without making changes
      --only <group>    Link only one group: shell | git | editors | config | tools
  -h, --help            Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--dry-run)
      DRY_RUN=true
      shift
      ;;
    --only)
      if [[ $# -lt 2 ]]; then
        echo "Error: --only requires a group name (shell|git|editors|config|tools)" >&2
        exit 1
      fi
      ONLY_GROUP="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

should_run() {
  local group="$1"
  [[ -z "$ONLY_GROUP" || "$ONLY_GROUP" == "$group" ]]
}

link_file() {
  local src="$DOTFILES_DIR/$1"
  local dest="$2"

  if [[ ! -e "$src" ]]; then
    echo "[warn] source missing, skipping: $src"
    return
  fi

  # Already linked to the exact target
  if [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
    echo "[ok]   already linked: $dest -> $src"
    return
  fi

  local dest_dir
  dest_dir="$(dirname "$dest")"

  if $DRY_RUN; then
    if [[ -e "$dest" || -L "$dest" ]]; then
      echo "[dry]  would back up: $dest -> $BACKUP_DIR/"
    fi
    echo "[dry]  would link:    $dest -> $src"
    return
  fi

  mkdir -p "$dest_dir"

  if [[ -e "$dest" || -L "$dest" ]]; then
    local rel_dest="${dest#"$HOME"/}"
    local backup_path="$BACKUP_DIR/$rel_dest"
    mkdir -p "$(dirname "$backup_path")"
    mv "$dest" "$backup_path"
    BACKUP_CREATED=true
    echo "[bak]  backed up: $dest -> $backup_path"
  fi

  ln -s "$src" "$dest"
  echo "[link] $dest -> $src"
}

echo "Dotfiles directory: $DOTFILES_DIR"
$DRY_RUN && echo "Mode: DRY RUN (no changes will be made)"
echo

if [[ -n "$ONLY_GROUP" ]]; then
  case "$ONLY_GROUP" in
    shell|git|editors|config|tools) ;;
    *)
      echo "Error: invalid group '$ONLY_GROUP' (expected: shell|git|editors|config|tools)" >&2
      exit 1
      ;;
  esac
fi

if should_run shell; then
  echo "--- Shell ---"
  link_file "shell/.zshrc"    "$HOME/.zshrc"
  link_file "shell/.zshenv"   "$HOME/.zshenv"
  link_file "shell/.zprofile" "$HOME/.zprofile"
  link_file "shell/.bashrc"   "$HOME/.bashrc"
  link_file "shell/.profile"  "$HOME/.profile"
fi

if should_run git; then
  echo "--- Git ---"
  link_file "git/.gitconfig" "$HOME/.gitconfig"
  link_file "git/ignore"     "$HOME/.config/git/ignore"
fi

if should_run editors; then
  echo "--- Editors ---"
  link_file "editors/vscode/settings.json"    "$HOME/.config/Code/User/settings.json"
  link_file "editors/cursor/settings.json"    "$HOME/.config/Cursor/User/settings.json"
  link_file "editors/cursor/keybindings.json" "$HOME/.config/Cursor/User/keybindings.json"
  link_file "editors/zed/settings.json"       "$HOME/.config/zed/settings.json"
fi

if should_run config; then
  echo "--- App Configs ---"
  link_file "config/gh/config.yml" "$HOME/.config/gh/config.yml"
  link_file "config/htop/htoprc"   "$HOME/.config/htop/htoprc"
fi

if should_run tools; then
  echo "--- Tools ---"
  link_file "tools/.tool-versions"   "$HOME/.tool-versions"
  link_file "tools/.selected_editor" "$HOME/.selected_editor"
fi

echo
if $BACKUP_CREATED; then
  echo "Existing files were backed up to: $BACKUP_DIR"
fi

if [[ ! -f "$HOME/.zshrc.local" ]]; then
  echo "Tip: copy shell/.zshrc.local.example to ~/.zshrc.local for private secrets/aliases."
fi

echo "Done."
