# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Theme
ZSH_THEME="robbyrussell"

# Oh My Zsh plugins
# Custom plugins are listed in tools/omz-plugins.txt and installed by bootstrap.sh
plugins=(
  git
  asdf
  zsh-autosuggestions
  zsh-syntax-highlighting
  fast-syntax-highlighting
  zsh-autocomplete
)

export ZSH_COMPDUMP="$ZSH/cache/.zcompdump-$HOST"

# Keep PATH entries unique
typeset -U path PATH

[ -d "$HOME/.bin" ] && export PATH="$HOME/.bin:$PATH"
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"

[ -f "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# ---- Languages & Runtime Managers ----

# Rust / Cargo
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Node Version Manager (nvm)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Foundry
[ -d "$HOME/.foundry/bin" ] && export PATH="$PATH:$HOME/.foundry/bin"

# Java
if command -v java >/dev/null 2>&1; then
  export JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"
  export PATH="$PATH:$JAVA_HOME/bin"
fi

# Android SDK
export ANDROID_HOME="$HOME/Android/Sdk"
[ -d "$ANDROID_HOME/emulator" ] && export PATH="$PATH:$ANDROID_HOME/emulator"
[ -d "$ANDROID_HOME/cmdline-tools/latest/bin" ] && export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
[ -d "$ANDROID_HOME/platform-tools" ] && export PATH="$ANDROID_HOME/platform-tools:$PATH"

# PHP Composer
[ -d "$HOME/.config/composer/vendor/bin" ] && export PATH="$HOME/.config/composer/vendor/bin:$PATH"

# Go
[ -d "/usr/local/go/bin" ] && export PATH="$PATH:/usr/local/go/bin"
if command -v go >/dev/null 2>&1; then
  export PATH="$PATH:$(go env GOPATH)/bin"
fi

# Starkli
[ -f "$HOME/.starkli/env" ] && . "$HOME/.starkli/env"

# Solana
[ -d "$HOME/.local/share/solana/install/active_release/bin" ] && \
  export PATH="$HOME/.local/share/solana/install/active_release/bin:$PATH"

# Clang / LLVM
[ -d "/usr/lib/llvm-14/lib" ] && export LIBCLANG_PATH="/usr/lib/llvm-14/lib"

# direnv
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook zsh)"

# GVM (Go Version Manager)
[[ -s "$HOME/.gvm/scripts/gvm" ]] && source "$HOME/.gvm/scripts/gvm"
# gvm overrides cd; its helpers (_encode/_decode) are not carried into Claude Code shell snapshots
[[ -n "$CLAUDECODE" ]] && (( $+functions[cd] )) && unfunction cd

# asdf
export ASDF_DATA_DIR="${ASDF_DATA_DIR:-$HOME/.asdf}"
[ -d "$ASDF_DATA_DIR/shims" ] && export PATH="$ASDF_DATA_DIR/shims:$PATH"

# SDKMAN
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# Homebrew (Linuxbrew)
[ -x "/home/linuxbrew/.linuxbrew/bin/brew" ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv >/dev/null 2>&1 && eval "$(pyenv init - zsh)"

# Bun
export BUN_INSTALL="$HOME/.bun"
[ -d "$BUN_INSTALL/bin" ] && export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
[ -d "$PNPM_HOME" ] && export PATH="$PNPM_HOME:$PATH"

# CRE
export CRE_INSTALL="$HOME/.cre"
[ -d "$CRE_INSTALL/bin" ] && export PATH="$CRE_INSTALL/bin:$PATH"

# OpenCode / Otigen / LM Studio / Flutter
[ -d "$HOME/.opencode/bin" ] && export PATH="$HOME/.opencode/bin:$PATH"
[ -d "$HOME/.otigen/bin" ] && export PATH="$HOME/.otigen/bin:$PATH"
[ -d "$HOME/.lmstudio/bin" ] && export PATH="$PATH:$HOME/.lmstudio/bin"
[ -d "$HOME/development/flutter/bin" ] && export PATH="$HOME/development/flutter/bin:$PATH"

# Kiro shell integration
[[ "$TERM_PROGRAM" == "kiro" ]] && command -v kiro >/dev/null 2>&1 && . "$(kiro --locate-shell-integration-path zsh)"

# ---- Custom Aliases ----
alias remove-grass='sudo apt remove grass grass-core grass-gui grass-doc'
alias valetup='valet start && sudo systemctl start mysql'
alias valetdown='valet stop'
alias start-server='python3 ~/Utils/server.py'
alias kcfree='sudo ~/Utils/free.sh'

# ---- Machine-local overrides & secrets (NOT tracked in Git) ----
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
