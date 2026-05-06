# .zshrc - sourced for interactive shells

# ----- oh-my-zsh -----
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""  # custom prompt below
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

# ----- history -----
HISTFILE=$HOME/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # share between sessions
setopt HIST_IGNORE_DUPS       # don't record consecutive dupes
setopt HIST_IGNORE_ALL_DUPS   # remove older dupes
setopt HIST_IGNORE_SPACE      # don't record commands starting with space
setopt HIST_REDUCE_BLANKS
setopt INC_APPEND_HISTORY

# ----- prompt: 2 lines, path:branch on top, ❯ on bottom -----
autoload -Uz vcs_info
precmd() {
  local branch=$(git symbolic-ref --short HEAD 2>/dev/null)
  local git_info=""
  if [[ -n "$branch" ]]; then
    git_info=":%F{green}${branch}%f"
    [[ -n $(git status --porcelain 2>/dev/null) ]] && git_info+=" %F{red}✗%f"
  fi
  PROMPT=$'\n'"%F{blue}%~%f${git_info}"$'\n'"%F{yellow}❯%f "
}

# ----- editor -----
export EDITOR="code --wait"
export VISUAL="$EDITOR"

# ----- SDKMAN (Java) -----
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# ----- yolo: claude with permissions skipped -----
yolo() {
  claude --dangerously-skip-permissions "$@"
}
