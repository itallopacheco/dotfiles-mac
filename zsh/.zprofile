# .zprofile - sourced for login shells, after .zshenv
# PATH and tool initialization that should be available to GUI apps too.

# Homebrew (Apple Silicon)
eval "$(/opt/homebrew/bin/brew shellenv)"

# Personal scripts
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"

# OrbStack: docker CLI
[[ -d "$HOME/.orbstack/bin" ]] && export PATH="$HOME/.orbstack/bin:$PATH"
