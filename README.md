# dotfiles-linux

Personal Linux (Ubuntu) dotfiles and machine bootstrap scripts.

## Structure

```text
dotfiles-linux/
├── install.sh                 # Creates symlinks into $HOME (with automatic backups)
├── bootstrap.sh               # Installs APT packages, Oh My Zsh + plugins, Brew, & extensions
├── shell/
│   ├── .zshrc                 # Zsh config (Oh My Zsh, language toolchains, aliases)
│   ├── .zshenv                # Zsh environment PATHs
│   ├── .zprofile              # Zsh login PATHs
│   ├── .bashrc                # Bash fallback config
│   ├── .profile               # POSIX login profile
│   └── .zshrc.local.example   # Template for untracked machine-local secrets/aliases
├── git/
│   ├── .gitconfig             # Git identity, gh credential helper, diff tool
│   └── ignore                 # Global gitignore (~/.config/git/ignore)
├── editors/
│   ├── vscode/                # settings.json + extensions.txt
│   ├── cursor/                # settings.json + keybindings.json + extensions.txt
│   └── zed/                   # settings.json
├── config/
│   ├── gh/config.yml          # GitHub CLI preferences (auth hosts.yml intentionally excluded)
│   └── htop/htoprc            # htop layout & display preferences
└── tools/
    ├── .tool-versions         # asdf pinned versions (scarb, starknet-foundry)
    ├── .selected_editor       # Default system editor
    ├── omz-plugins.txt        # Custom Oh My Zsh plugin repositories
    └── packages/
        ├── apt.txt            # Core Ubuntu CLI packages
        ├── brew.txt           # Homebrew (Linuxbrew) formulae
        └── snap.txt           # Optional Snap desktop apps
```

## Quick Start

### 1. Preview changes (dry run)

```bash
./install.sh --dry-run
```

### 2. Symlink configs into your home directory

```bash
./install.sh
```

Existing files are automatically backed up to `~/.dotfiles-backup/<timestamp>/` before any symlink is created. You can also link a single group:

```bash
./install.sh --only shell
./install.sh --only git
./install.sh --only editors
./install.sh --only config
./install.sh --only tools
```

### 3. Bootstrap a fresh Ubuntu machine

```bash
# Preview what will be installed
./bootstrap.sh --dry-run

# Install APT packages, Oh My Zsh + plugins, Brew formulae, and editor extensions
./bootstrap.sh

# Optionally include Snap desktop apps as well
./bootstrap.sh --all
```

## Secrets & Machine-Specific Config

Never commit API keys, tokens, or private SSH hosts into this repository. Put them in `~/.zshrc.local` (which is automatically sourced by `.zshrc` if present and ignored by Git):

```bash
cp shell/.zshrc.local.example ~/.zshrc.local
```

## Publishing to GitHub

Before pushing to a public repo:

1. Review `git/.gitconfig` if you prefer using a GitHub noreply email instead of your personal email.
2. Create a repo on GitHub (e.g. `dotfiles-linux`) and push:

```bash
git remote add origin https://github.com/<your-username>/dotfiles-linux.git
git push -u origin main
```
