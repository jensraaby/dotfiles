# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# zinit auto-install
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -d "$ZINIT_HOME" ]]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

# Plugins
zinit light zsh-users/zsh-autosuggestions
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-history-substring-search

# fzf shell integration (brew-managed)
[[ -f "$(brew --prefix)/opt/fzf/shell/key-bindings.zsh" ]] && \
  source "$(brew --prefix)/opt/fzf/shell/key-bindings.zsh"
[[ -f "$(brew --prefix)/opt/fzf/shell/completion.zsh" ]] && \
  source "$(brew --prefix)/opt/fzf/shell/completion.zsh"

# direnv hook
command -v direnv &>/dev/null && eval "$(direnv hook zsh)"

# Source work config if present
[[ -f ~/.config/zsh/work.zsh ]] && source ~/.config/zsh/work.zsh

# Git aliases
alias g='git'
alias gst='git status'
alias gfa='git fetch --all --prune'
alias glo='git log --oneline --decorate'
alias gl='git pull'
alias gp='git push'

# Starship prompt (must be last)
eval "$(starship init zsh)"
