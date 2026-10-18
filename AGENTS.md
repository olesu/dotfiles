# AGENTS.md

This file provides guidance to AI coding agents (Antigravity, Claude Code, etc.) when working with code in this repository.

## Repository Overview

Personal macOS dotfiles. Run `bash install.sh` to create all symlinks. iTerm2, zsh sourcing, and launchd loading are manual (instructions printed by the script).

**Symlink targets (managed by `install.sh`):**

- `nvim/` → `~/.config/nvim`
- `ghostty/config` → `~/.config/ghostty/config`
- `tmux/tmux.conf` → `~/.tmux.conf`
- `gitmux/gitmux.conf` → `~/.gitmux.conf`
- `git/gitconfig` → `~/.gitconfig`
- `lazygit/config.yml` → `~/.config/lazygit/config.yml`
- `claude/CLAUDE.md` → `~/.claude/CLAUDE.md`
- `claude/scripts/statusline.sh`, `claude/scripts/tmux_status_claude.sh` → `~/.claude/scripts/` (individual file symlinks; other `scripts/*.sh` are invoked directly via `~/.dotfiles/scripts/`, not mirrored here)
- `claude/commands/*.md` → `~/.claude/commands/*.md` (individual file symlinks)
- `claude/agents/*.md` → `~/.claude/agents/*.md` (individual file symlinks)
- `launchd/*.plist` → `~/Library/LaunchAgents/*.plist`
- `bin/gh` → `~/.local/bin/gh` (wrapper script — see `bin/` below)
- `zsh/zshrc.zsh` — sourced from `~/.zshrc` (not a symlink; added manually)
- `iterm2/` — iTerm2 reads via *Settings → General → Preferences → Load preferences from a custom folder*

**Not version-controlled:** `~/.claude/settings.json` is a plain local file, not a dotfiles symlink. Claude Code rewrites fields in it at runtime (e.g. `model`), which made it a poor fit for git — every session could produce an unintentional diff. It used to be tracked as `claude/settings.json`; if reproducing this setup on a new machine, recreate it by hand.

## Common Commands

```bash
# Install all Homebrew dependencies
brew bundle

# Reload zsh config
exec zsh

# Profile zsh startup time
zsh -i -c exit

# Rebuild antidote plugin bundle
antidote bundle

# Install/update Neovim plugins (inside Neovim)
:Lazy sync

# Install TPM tmux plugins (inside tmux)
prefix + I   # prefix is Ctrl-a

# Reload tmux config
prefix + r
```

## Architecture

### Zsh (`zsh/`)

Modular config sourced by `zshrc.zsh`:

- `env.zsh` — environment variables (FZF, Python venv path, iTerm integration)
- `aliases.zsh` — minimal aliases (`bat` as `cat`, `cless` as `less`)
- `functions.zsh` — custom functions: `mkcd`, `extract`, `dev`, `commit`
- `plugins.zsh` — Antidote loader
- `zsh_plugins.txt` — Antidote plugin manifest (Oh My Zsh plugins + zsh-users plugins)

The `dev()` function jumps to a project directory, activates venv if present, and creates/attaches a tmux session. The `commit()` function is an interactive conventional commit helper.

### Neovim (`nvim/`)

Built on **LazyVim** framework. `init.lua` bootstraps `lua/config/lazy.lua`.

**Config layer** (`lua/config/`):

- `lazy.lua` — LazyVim setup with extras (Copilot, TypeScript, Python, Telescope, Prettier, Neotest, etc.)
- `options.lua` — sets Python venv path to `.dotfiles/.venv`
- `keymaps.lua` — minimal additions (jk → ESC)
- `autocmds.lua` — auto-detects project venvs for Python files

**Plugin overrides** (`lua/plugins/`): One file per plugin — each overrides or extends a single LazyVim plugin spec. Check `ls lua/plugins/` for the current list.

### Tmux (`tmux/`)

Prefix is `Ctrl-a`. Vim-tmux-navigator enables seamless `Ctrl-hjkl` navigation between Neovim splits and tmux panes. TPM manages plugins; auto-installs if missing.

### Ghostty (`ghostty/`)

Terminal emulator config. Uses **Catppuccin Mocha** theme (matching tmux and Neovim) with `window-theme = dark` to force dark mode regardless of macOS system appearance.

### Starship

No custom config tracked in this repo — uses Starship's built-in prompt defaults. (Previously had a Catppuccin Mocha `starship.toml`; removed in favor of defaults.)

### Python venv (`.venv/`)

Used exclusively for Neovim's Python provider (`pynvim`). Path is hardcoded in `nvim/lua/config/options.lua`.

## Git workflow

This is a personal repo — pushing directly to `main` is the normal workflow.

### launchd (`launchd/`)

Scheduled macOS agents loaded via `~/Library/LaunchAgents/`. Setup for each plist:

```bash
ln -sf ~/.dotfiles/launchd/<name>.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/<name>.plist
```

Current agents:

- `com.olesu.update-claude-code.plist` — daily at 09:00, `brew upgrade claude-code`
- `com.olesu.janitor.plist` — Mondays at 09:00, full brew maintenance via `scripts/janitor.sh`

Logs land in `~/Library/Logs/`.

### Scripts (`scripts/`)

Shell scripts called by launchd agents or run manually.

- `janitor.sh` — runs `brew update`, `brew upgrade`, `brew autoremove`, `brew cleanup`, `brew doctor`
- `supply_chain_check.sh` — verifies integrity of supply chain pins
- `lib.sh` — shared helpers; source this in any script that needs `_gh()` (calls `$HOME/.local/bin/gh` directly to bypass PATH ordering issues in agent bash environments)
- `gh-repo-name.sh` — prints `owner/repo` for the current directory; exits non-zero with a message if not in a GitHub repo
- `gh-issue-list.sh` — fetches open issues as JSON (`--limit 100`); accepts optional `--limit N`
- `gh-issue-view.sh <number>` — fetches a single issue as JSON including comments
- `gh-issue-show.sh <number>` — renders a single issue in native `gh` formatting with comments, for reading rather than programmatic parsing
- `gh-issue-fields.sh <number>` — extracts title, state, labels, and body from an issue via `gh-issue-view.sh` piped through `jq`, for scripts that need a single field instead of ad-hoc JSON parsing
- `gh-issue-create.sh <title> [label...]` — creates an issue; body is read from stdin, prints the created issue URL
- `gh-label-list.sh` — fetches the current repo's labels as JSON (name, description)
- `git-commit.sh <message>` — stages tracked changes (`git add -u`) and commits with the given message
- `git-push.sh` — pushes the current branch
- `git-snapshot.sh` — prints current branch, `git status`, `git diff`, and `git log --oneline -5` in one shot, for pre-commit review
- `check-paired-issue.sh <commit message>` — advisory check for FlexLoan's paired cross-repo issue convention; not used by anything in this repo — invoked cross-repo by absolute path from the FlexLoan repos' own agent hooks (`~/Developer/FlexLoan/{Backend,Swift-Frontend}`), which is why it's centralized here instead of duplicated in each

### Claude skills (`claude/commands/`)

Slash commands available in any Claude Code session. Symlinked to `~/.claude/commands/`.

**GitHub issue workflow:**

- `/list-issues` — fetch open issues, prioritize (priority/severity labels → bugs → recency), recommend what to work on next
- `/view-issue <number>` — fetch and render a single issue with comments
- `/file-issue` — draft and create a new issue, applying existing repo labels where they fit
- `/kickoff <number>` — structured planning session: discuss approach, build test list, post plan as issue comment

**Development workflow:**

- `/ship` — stage, commit (Conventional Commits), and push in one step
- `/tdd` — red-green-refactor loop guide
- `/code-review` — review current diff for bugs and cleanup opportunities

**Project setup:**

- `/xcode-setup` — verify Xcode MCP is wired up correctly
- `/playwright-setup` — add Playwright e2e testing to a native project
- `/swift-lsp` — configure SourceKit-LSP for Swift projects

**Dotfiles maintenance:**

- `/janitor` — run brew maintenance and system cleanup
- `/skill-authoring` — scaffold a new skill file with correct format and triggers
- `/extract-to-script` — move inline bash logic into `scripts/`
- `/import-claude-config` — import settings from `~/.claude` into dotfiles
- `/scope-plugins` — move a Claude plugin from global to project scope

### Bin wrappers (`bin/`)

Personal binary wrappers symlinked into `~/.local/bin/` (which is in `$PATH` ahead of Homebrew).

- `gh` — wraps `/opt/homebrew/bin/gh`: unsets `GITHUB_TOKEN` before calling `op plugin run`, so any agent's injected token (which is often stale) doesn't override 1Password credentials.

## Conventions

- **Conventional Commits**: `<type>(<scope>): <message>` — scopes match directory names (zsh, nvim, tmux, ghostty, starship)
- **Neovim plugins**: add new plugin specs as individual files in `lua/plugins/`
- **Zsh additions**: new shell functions go in `functions.zsh`, new aliases in `aliases.zsh`
- The `nvim/lazy-lock.json` is the Neovim plugin lockfile — commit updates after `:Lazy sync`
- `.shellcheckrc` at the repo root pins shellcheck's severity/shell/optional-check settings for `git/hooks/pre-commit`
