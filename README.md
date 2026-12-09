# dotfiles-mac

Personal macOS dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/).
Each top-level directory is a stow package mirroring the home directory layout.

Inspired by [leandronsp/dotfiles](https://github.com/leandronsp/dotfiles).

## Packages

| Package   | What it manages                                              |
| --------- | ------------------------------------------------------------ |
| `git`     | `.gitconfig` (with optional work/local includes)             |
| `zsh`     | `.zshenv`, `.zprofile`, `.zshrc` (oh-my-zsh, prompt, SDKMAN) |
| `ghostty` | `.config/ghostty/config` (Gruvbox Dark, ZedMono Nerd Font)   |
| `tmux`    | `.tmux.conf` + `.tmux.cheatsheet.md` (Everforest, prefix C-a)|
| `claude`  | `.claude/` (CLAUDE.md, skills, agents, statusline)           |

## Fresh macOS setup

### 1. Xcode Command Line Tools

```bash
xcode-select --install
```

Provides `git`, `make`, `curl`, `clang`.

### 2. Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 3. Brew packages

Everything lives in the `Brewfile`, so a fresh machine needs one command.
It needs the repo cloned, so either jump to step 7 and come back, or run
the short install below now and `brew bundle install` later:

```bash
cd ~/Projects/dotfiles-mac && brew bundle install
```

That installs the formulae, the casks (apps and fonts), the VS Code
extensions and the Go tools in one pass. To install only what the
dotfiles themselves need, without the GUI apps:

```bash
brew install stow tmux glow reattach-to-user-namespace agent-browser gh
brew install --cask ghostty font-zed-mono-nerd-font
```

| Package                       | Used by                                       |
| ----------------------------- | --------------------------------------------- |
| `stow`                        | symlink manager for the dotfiles              |
| `tmux`                        | terminal multiplexer                          |
| `glow`                        | `prefix /` cheatsheet popup in tmux           |
| `reattach-to-user-namespace`  | tmux clipboard integration on macOS           |
| `agent-browser`               | Claude `/qa` and `/browser` skills            |
| `gh`                          | Claude `/po` and `/commit --pr` skills (GitHub) |
| `ghostty` (cask)              | terminal emulator                             |
| `font-zed-mono-nerd-font`     | terminal font configured in Ghostty           |

`jq` is used by `make sync-claude` and ships with macOS at `/usr/bin/jq`,
so it is not in the `Brewfile`.

Apps with no cask, install by hand: Xcode (App Store), Maestri,
PrimoDock, IRPF.

To refresh the `Brewfile` after installing something new:

```bash
brew bundle dump --force
```

After installing `agent-browser`, run `agent-browser install` once
to download the bundled Chromium build.

### 4. Oh My Zsh

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

Then install the two plugins referenced in `.zshrc`:

```bash
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
  ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting \
  ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
```

### 5. SDKMAN (Java)

```bash
curl -s "https://get.sdkman.io" | bash
sdk install java
```

`.zshrc` sources SDKMAN automatically when the directory exists.

### 6. Claude Code

```bash
npm install -g @anthropic-ai/claude-code
```

(Node is required. Install via `brew install node` or `mise use -g node@lts`.)

### 7. Clone and install

```bash
git clone git@github.com:<you>/dotfiles-mac.git ~/Projects/dotfiles-mac
cd ~/Projects/dotfiles-mac
make deps           # verify everything from steps 1-6
make install        # stow all packages + sync-claude
source ~/.zshrc     # reload shell
```

## Make targets

```
make help           Show all available commands
make deps           Check required binaries and directories
make install        Stow all packages (idempotent) + sync-claude
make restow         Re-stow all packages after changes
make stow-<pkg>     Stow a single package (e.g. make stow-zsh)
make unstow-<pkg>   Unstow a single package
make check          Verify symlinks (OK/DIRTY per package)
make lint           Catch hardcoded /Users/ paths in tracked files
make sync-claude    Merge settings.local.json into ~/.claude/settings.json
```

## Adding a new package

1. Create a directory at the repo root named after the package.
2. Mirror the home directory layout inside it (e.g. `nvim/.config/nvim/...`).
3. Add the package name to `PACKAGES` in `Makefile`.
4. `make stow-<pkg>` and verify with `make check`.

## Conventions

- **Stage explicitly.** Never `git add -A` or `git add .`. Hidden machine state and secrets sneak in that way.
- **Run `make lint` before pushing.** Hardcoded `/Users/` paths break portability.
- **Run `make check` after moving files between packages** to refresh symlinks.

## Not tracked

- `~/.zshrc.local` — machine-specific shell config (sourced by `.zshrc` if present)
- `~/.claude/settings.json` — machine-managed by Claude Code; portable keys are merged from `settings.local.json` via `make sync-claude`
- `git/.config/git/work` and `git/.config/git/local` — ignored to allow per-context git identity

## Claude integration

`claude/.claude/` ships a global `CLAUDE.md`, a custom statusline,
ten skills (`/commit`, `/handoff`,
`/bugfix`, `/sync`, `/skill-creator`, `/qa`, `/browser`, `/dev`,
`/po`, `/review`), and seven user-level agents (`scout`, three
reviewers, `review-auditor`, `tdd-driver`, `tdd-navigator`).

The statusline prints model, ctx% and rate-limit usage in Claude Code.
Inside tmux it also writes `/tmp/claude-statusline-<pane_id>`, which the
tmux status bar reads.

## Tmux

- Prefix: `Ctrl+a`
- `prefix r` reload config
- `prefix /` open cheatsheet popup
- `prefix ?` list all bindings (built-in)
- vim-style pane navigation (`hjkl`) and resize (`HJKL`)
- splits open in current path (`prefix |`, `prefix -`)
- Everforest theme matching tig/nvim conventions

Full reference: [`tmux/.tmux.cheatsheet.md`](tmux/.tmux.cheatsheet.md).
