# Dot Files Repository - Agent Guidelines

## Project Type
Personal dotfiles configuration repository containing Neovim configs, shell configurations, terminal emulators, and development tool setups. Managed with [GNU Stow](https://www.gnu.org/software/stow/) via Makefile.

## Installation and Setup

Prerequisites:
```bash
brew install stow
```

Commands:
- **Prerequisites check**: `make check` - verifies stow and other tools are installed
- **Preview**: `make dry-run` - preview what stow would do
- **Install all**: `make install` - creates symbolic links via GNU Stow
- **Individual packages**: `make install-shell`, `make install-nvim`, `make install-kitty`, `make install-tmux`, `make install-git`, `make install-starship`, `make install-bat`, `make install-raycast`, `make install-search`, `make install-ssh`, `make install-tools`

This creates symbolic links for:
- Shell config (`~/.zshrc`, `~/.zprofile`, `~/.config/zsh/`)
- Neovim config (`~/.config/nvim`)
- Kitty config (`~/.config/kitty/kitty.conf`)
- Tmux config (`~/.tmux.conf.local`)
- Git config (`~/.gitconfig`, `~/.config/git/ignore`)
- Starship prompt (`~/.config/starship.toml`)
- Bat config (`~/.config/bat/`)
- Raycast Script Commands (`~/.config/raycast/scripts/`)

Project-specific documentation and tooling config belong in **each application repository**, not in this dotfiles repo.

## Architecture

### Neovim Configuration
- **Plugin Manager**: Uses Lazy.nvim for plugin management
- **Structure**:
  - `init.lua`: Main entry point, sets up Lazy.nvim and imports modules
  - `lua/settings.lua`: Core Neovim settings and options
  - `lua/mappings.lua`: Key mappings
  - `lua/autocmds.lua`: Auto commands
  - `lua/plugins/`: Plugin configurations organized by functionality
- **Requires Neovim 0.11+** (`vim.lsp.config` / `vim.lsp.enable`, `after/lsp/*.lua`)
- **Key Features**:
  - Disabled built-in plugins for performance
  - Leader key: `<Space>`, Local leader: `,`
  - 2-space indentation, 120 character line width
  - Persistent undo, relative line numbers

## Build/Lint/Test Commands
- **Check everything**: `make lint` - stylua `--check` on the Neovim config, shellcheck on the bash tools and
  Raycast scripts, `zsh -n` on the zsh files. Run it before reporting work done.
- **Fix Lua formatting**: `make lint-fix` (stylua via `.stylua.toml`)
- **Swift tools**: `make install-tools` rebuilds a tool only when its `.swift` source changed; compile errors fail
  the build.
- **Stow changes**: `make dry-run` shows what stow would link. There is no package.json / yarn here.

## Code Style Guidelines

### Lua (Neovim configs)
- Configured via `.stylua.toml`
- 2-space indentation, 120 character line width
- Single quotes preferred (`quote_style = "AutoPreferSingle"`)
- No call parentheses for single string/table args (`no_call_parentheses = true`)
- Module pattern: `local M = {}` and return plugin spec
- Format on save enabled via conform.nvim with stylua

### Shell
- Tools in `tools/` are bash; keep them shellcheck-clean (`make lint`).
- Interactive helpers live in `shell/.config/zsh/*.zsh` (zsh syntax). Agents' shells inherit these aliases and
  functions, so don't shadow system commands (e.g. `reset`) and keep `ls` working without a TTY.
- Work-only helpers with company identifiers go in the untracked `~/.config/zsh/work.zsh` (this repo is public).

### General
- Focus on dotfile consistency and Neovim plugin configuration
- Respect existing formatting and structure patterns
- Use descriptive variable names, avoid abbreviations
- Neovim config uses modern Lua API and disables legacy providers
- Terminal configurations support true color and Nerd Font icons
- All symbolic links are managed through GNU Stow via `make install` - avoid manual linking

## Utilities
- `check_secure_input`: Python script to identify processes using macOS Secure Input
- `tms`: Tmux session manager for project-based workflows (installed to `~/.local/bin/tms`)
- `tmux-ssh-passthrough`: Fills the `ssh_pending` key table so a single backtick goes to a nested tmux in ssh panes
  and a double backtick reaches the local tmux; called from `.tmux.conf.local` (installed to `~/.local/bin/tmux-ssh-passthrough`)
- `remote-desktop`: Sets up macOS Screen Sharing over Tailscale (`setup`, `status`, `list`, `connect`, `autolock on|off`, `viewer on|off`, `undo`); `setup` also installs a root LaunchDaemon (a root-owned copy of the script in `/usr/local/libexec`, log in `/var/log/remote-desktop-autolock.log`) that locks the Mac when the last Screen Sharing client disconnects and ends sessions after 10 min without input by restarting `screensharingd` (`REMOTE_DESKTOP_IDLE_MINUTES`); after changing the script, rerun `autolock on` to refresh the root copy; a user LaunchAgent (`viewer on|off`, installed by `setup` and `connect`) quits Screen Sharing on the viewing Mac once its last session ends, however it was opened, because the viewer otherwise reconnects silently with the saved password (log `~/.local/state/remote-desktop/viewer.log`); connections are counted with `lsof`, since `netstat` under Homebrew's bash lists none on recent macOS; run `setup` on each Mac, then `connect` from the other (installed to `~/.local/bin/remote-desktop`)
- `disk-cleanup`: Frees disk space from developer caches, Docker data, stale `node_modules` and venvs, old temp files,
  merged git worktrees and unused Node/Rust versions; `--dry-run` shows what would go, `--report` where the space goes,
  `--history` past runs (`~/.local/state/disk-cleanup/history.tsv`), `--json` for scripts. Meant to be shared on its own, so it stays one bash 3.2
  file with no personal paths: machine settings live in `~/.config/disk-cleanup/config`, extra cleanups in
  `~/.config/disk-cleanup/steps.d/*.sh`. New built-in cleanups are `register_step` blocks inside the script (report-only
  places are `register_spot`); deletes must go through `run` or `remove_path` so dry-run stays honest (installed to `~/.local/bin/disk-cleanup`)
- `jump-display`: Teleports mouse cursor across connected monitors dynamically or via env overrides (installed to `~/.local/bin/jump-display`)
- `link-router`: Cross-browser and multi-profile smart URL router based on domain rules (installed to `~/.local/bin/link-router`)

### Raycast Script Commands
Stored in `raycast/.config/raycast/scripts/` and installed to `~/.config/raycast/scripts/` via `make install` or `make install-raycast`:
- `jump-display-next.sh`: Teleport mouse cursor to next display and automatically focus the top window.
- `jump-display-1.sh`: Teleport mouse cursor to display 1 and focus the top window.
- `jump-display-2.sh`: Teleport mouse cursor to display 2 and focus the top window.
- `jump-display-3.sh`: Teleport mouse cursor to display 3 and focus the top window.
- `smart-open-url.sh`: Open URL in clipboard with matched browser and profile.

Scripts source `_env.sh` to set `HOME` and `PATH` (Raycast runs non-login shells where `HOME` is often unset).

Setup in Raycast on any machine:
1. Open Raycast Settings (`Cmd + ,`) -> **Extensions**.
2. Click **Add Extension** / `+` -> **Add Script Directory**.
3. Select `~/.config/raycast/scripts`.
4. Assign global hotkeys directly in Raycast Settings (e.g. `Jump to Next Display`).
