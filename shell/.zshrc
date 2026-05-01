# =============================================================================
# ~/.zshrc  (managed by dotfiles — edit at ~/.dotfiles/shell/.zshrc)
# =============================================================================

# ---- Instant prompt (keep near top) ----------------------------------------
# Speeds up zsh startup — safe to leave in
# [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]] && ...
# (not using p10k, using Starship instead — no instant-prompt needed)

# ---- History ----------------------------------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_DUPS       # don't store duplicates
setopt HIST_IGNORE_SPACE      # don't store lines starting with space
setopt HIST_VERIFY            # confirm before running history expansion
setopt SHARE_HISTORY          # share history across sessions
setopt EXTENDED_HISTORY       # save timestamp + duration

# ---- Options ----------------------------------------------------------------
setopt AUTO_CD                # cd by typing directory name
setopt CORRECT                # suggest corrections for mistyped commands
setopt GLOB_DOTS              # include dotfiles in globs
setopt NO_CASE_GLOB           # case-insensitive globbing
setopt INTERACTIVE_COMMENTS   # allow # comments in interactive shell

# ---- Completion -------------------------------------------------------------
autoload -Uz compinit
# Only regenerate .zcompdump once per day (faster shell startup)
if [[ -n "$HOME/.zcompdump"(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

zstyle ':completion:*' menu select               # arrow-key menu
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:kill:*' force-list always

# ---- Key bindings -----------------------------------------------------------
bindkey -e                                   # emacs-style (Ctrl-A, Ctrl-E, etc.)
bindkey '^[[A' history-search-backward       # Up arrow searches history
bindkey '^[[B' history-search-forward        # Down arrow searches history
bindkey '^R' history-incremental-search-backward

# ---- fzf (if installed) -----------------------------------------------------
if command -v fzf &>/dev/null; then
  # Shell integration
  if [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
    source /usr/share/doc/fzf/examples/key-bindings.zsh         # Linux apt
  elif [[ -f "$(brew --prefix 2>/dev/null)/opt/fzf/shell/key-bindings.zsh" ]]; then
    source "$(brew --prefix)/opt/fzf/shell/key-bindings.zsh"    # macOS brew
  fi

  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git 2>/dev/null || find . -type f'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_DEFAULT_OPTS='
    --height 40%
    --layout reverse
    --border rounded
    --info inline
    --bind "ctrl-/:toggle-preview"
    --preview "bat --color=always --style=numbers --line-range=:100 {} 2>/dev/null || cat {}"
  '
fi

# ---- Plugins (cloned by install.sh, no plugin manager needed) ---------------
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.zsh}"

[[ -f "$ZSH_CUSTOM/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$ZSH_CUSTOM/zsh-autosuggestions/zsh-autosuggestions.zsh"

[[ -f "$ZSH_CUSTOM/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
  source "$ZSH_CUSTOM/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

[[ -d "$ZSH_CUSTOM/zsh-completions/src" ]] && \
  fpath=("$ZSH_CUSTOM/zsh-completions/src" $fpath)

# ---- Shared config ----------------------------------------------------------
[[ -f "$HOME/.exports" ]]   && source "$HOME/.exports"
[[ -f "$HOME/.aliases" ]]   && source "$HOME/.aliases"
[[ -f "$HOME/.functions" ]] && source "$HOME/.functions"

# ---- Local overrides (machine-specific, not in repo) ------------------------
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# ---- Starship prompt (must be last) -----------------------------------------
command -v starship &>/dev/null && eval "$(starship init zsh)"
