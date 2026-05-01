# =============================================================================
# ~/.bashrc  (managed by dotfiles — edit at ~/.dotfiles/shell/.bashrc)
# Used as fallback on Ubuntu VMs that don't have zsh, or in non-interactive
# bash sessions (e.g. scripts, scp).
# =============================================================================

# If not running interactively, stop here
[[ $- != *i* ]] && return

# ---- History ----------------------------------------------------------------
HISTSIZE=100000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT="%F %T "
shopt -s histappend
shopt -s cmdhist

# ---- Shell options ----------------------------------------------------------
shopt -s autocd 2>/dev/null
shopt -s checkwinsize
shopt -s globstar 2>/dev/null

# ---- Completion -------------------------------------------------------------
if ! shopt -oq posix; then
  if [[ -f /usr/share/bash-completion/bash_completion ]]; then
    source /usr/share/bash-completion/bash_completion
  elif [[ -f /etc/bash_completion ]]; then
    source /etc/bash_completion
  fi
fi

# ---- Shared config ----------------------------------------------------------
[[ -f "$HOME/.exports" ]]   && source "$HOME/.exports"
[[ -f "$HOME/.aliases" ]]   && source "$HOME/.aliases"
[[ -f "$HOME/.functions" ]] && source "$HOME/.functions"

# ---- Local overrides --------------------------------------------------------
[[ -f "$HOME/.bashrc.local" ]] && source "$HOME/.bashrc.local"

# ---- Starship prompt --------------------------------------------------------
command -v starship &>/dev/null && eval "$(starship init bash)"
