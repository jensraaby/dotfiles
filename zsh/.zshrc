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

# fzf (if installed)
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# direnv hook
command -v direnv &>/dev/null && eval "$(direnv hook zsh)"

# Source work config if present
[[ -f ~/.config/zsh/work.zsh ]] && source ~/.config/zsh/work.zsh

# Starship prompt (must be last)
eval "$(starship init zsh)"
