#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

RUN_APT=false
RUN_OMZ=false
RUN_BREW=false
RUN_EDITORS=false
RUN_SNAP=false
DRY_RUN=false
ANY_EXPLICIT=false

usage() {
  cat <<'EOF'
Usage: ./bootstrap.sh [OPTIONS]

Install Ubuntu CLI packages, Oh My Zsh + custom plugins, Homebrew formulae,
editor extensions, and (optionally) Snap desktop apps.

By default (no flags), runs: --apt --omz --brew --editors.

Options:
      --apt       Install APT CLI packages from tools/packages/apt.txt
      --omz       Install Oh My Zsh and custom plugins from tools/omz-plugins.txt
      --brew      Install Homebrew formulae from tools/packages/brew.txt (if brew exists)
      --editors   Install VS Code and Cursor extensions (if CLIs are available)
      --snap      Install optional Snap apps from tools/packages/snap.txt
      --all       Run everything, including --snap
  -n, --dry-run   Print commands without executing them
  -h, --help      Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --apt)     RUN_APT=true; ANY_EXPLICIT=true; shift ;;
    --omz)     RUN_OMZ=true; ANY_EXPLICIT=true; shift ;;
    --brew)    RUN_BREW=true; ANY_EXPLICIT=true; shift ;;
    --editors) RUN_EDITORS=true; ANY_EXPLICIT=true; shift ;;
    --snap)    RUN_SNAP=true; ANY_EXPLICIT=true; shift ;;
    --all)
      RUN_APT=true; RUN_OMZ=true; RUN_BREW=true; RUN_EDITORS=true; RUN_SNAP=true
      ANY_EXPLICIT=true
      shift
      ;;
    -n|--dry-run) DRY_RUN=true; shift ;;
    -h|--help)    usage; exit 0 ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! $ANY_EXPLICIT; then
  RUN_APT=true
  RUN_OMZ=true
  RUN_BREW=true
  RUN_EDITORS=true
fi

run_cmd() {
  if $DRY_RUN; then
    echo "[dry] $*"
  else
    "$@"
  fi
}

read_list() {
  local file="$1"
  grep -Ev '^\s*(#|$)' "$file" || true
}

install_apt() {
  echo "=== Installing APT packages ==="
  if ! command -v apt-get >/dev/null 2>&1; then
    echo "[skip] apt-get not found"
    return
  fi
  mapfile -t pkgs < <(read_list "$DOTFILES_DIR/tools/packages/apt.txt")
  if [[ ${#pkgs[@]} -eq 0 ]]; then
    echo "[skip] no APT packages listed"
    return
  fi
  run_cmd sudo apt-get update
  run_cmd sudo apt-get install -y "${pkgs[@]}"
}

install_omz() {
  echo "=== Setting up Oh My Zsh & plugins ==="
  local zsh_dir="${ZSH:-$HOME/.oh-my-zsh}"
  local zsh_custom="${ZSH_CUSTOM:-$zsh_dir/custom}"

  if [[ ! -d "$zsh_dir" ]]; then
    echo "[info] Installing Oh My Zsh (keeping existing .zshrc)..."
    if $DRY_RUN; then
      echo "[dry] RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \"\$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)\""
    else
      RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
    fi
  else
    echo "[ok]   Oh My Zsh already installed at $zsh_dir"
  fi

  run_cmd mkdir -p "$zsh_custom/plugins"
  while read -r name url; do
    [[ -z "${name:-}" || -z "${url:-}" ]] && continue
    local target="$zsh_custom/plugins/$name"
    if [[ -d "$target" ]]; then
      echo "[ok]   plugin already installed: $name"
    else
      echo "[info] cloning plugin: $name"
      run_cmd git clone --depth=1 "$url" "$target"
    fi
  done < <(read_list "$DOTFILES_DIR/tools/omz-plugins.txt")

  if command -v zsh >/dev/null 2>&1 && [[ "${SHELL:-}" != "$(command -v zsh)" ]]; then
    echo "[tip]  To make Zsh your default shell, run: chsh -s \"\$(command -v zsh)\""
  fi
}

install_brew() {
  echo "=== Installing Homebrew formulae ==="
  local brew_bin=""
  if command -v brew >/dev/null 2>&1; then
    brew_bin="$(command -v brew)"
  elif [[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ]]; then
    brew_bin="/home/linuxbrew/.linuxbrew/bin/brew"
  fi

  if [[ -z "$brew_bin" ]]; then
    echo "[skip] brew not installed (install from https://brew.sh if desired)"
    return
  fi

  mapfile -t formulae < <(read_list "$DOTFILES_DIR/tools/packages/brew.txt")
  if [[ ${#formulae[@]} -gt 0 ]]; then
    run_cmd "$brew_bin" install "${formulae[@]}"
  fi
}

install_editors() {
  echo "=== Installing editor extensions ==="
  if command -v code >/dev/null 2>&1; then
    while read -r ext; do
      [[ -z "$ext" ]] && continue
      run_cmd code --install-extension "$ext" --force
    done < <(read_list "$DOTFILES_DIR/editors/vscode/extensions.txt")
  else
    echo "[skip] VS Code CLI ('code') not found"
  fi

  if command -v cursor >/dev/null 2>&1; then
    while read -r ext; do
      [[ -z "$ext" ]] && continue
      run_cmd cursor --install-extension "$ext" --force
    done < <(read_list "$DOTFILES_DIR/editors/cursor/extensions.txt")
  else
    echo "[skip] Cursor CLI ('cursor') not found"
  fi
}

install_snap() {
  echo "=== Installing Snap packages ==="
  if ! command -v snap >/dev/null 2>&1; then
    echo "[skip] snap not found"
    return
  fi

  while read -r pkg flags; do
    [[ -z "${pkg:-}" ]] && continue
    if [[ -n "${flags:-}" ]]; then
      # shellcheck disable=SC2086
      run_cmd sudo snap install "$pkg" $flags
    else
      run_cmd sudo snap install "$pkg"
    fi
  done < <(read_list "$DOTFILES_DIR/tools/packages/snap.txt")
}

$RUN_APT     && install_apt
$RUN_OMZ     && install_omz
$RUN_BREW    && install_brew
$RUN_EDITORS && install_editors
$RUN_SNAP    && install_snap

echo "Bootstrap complete."
