# Must stay at the top: Powerlevel10k instant prompt.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
export HIST_STAMPS="%F %T"

typeset -U path
path=(~/.local/bin $path)

# Dracula for zsh-syntax-highlighting; must be set before the plugin loads.
typeset -gA ZSH_HIGHLIGHT_STYLES
() {
  local color tokens token
  for color tokens in \
    '#6272A4' 'comment' \
    '#50FA7B' 'alias suffix-alias global-alias function command' \
    '#FFB86C' 'single-hyphen-option double-hyphen-option' \
    '#BD93F9' 'back-quoted-argument history-expansion' \
    '#8BE9FD' 'builtin reserved-word hashed-command' \
    '#FF79C6' 'commandseparator back-quoted-argument-delimiter back-double-quoted-argument back-dollar-quoted-argument path_pathseparator path_prefix_pathseparator' \
    '#F1FA8C' 'single-quoted-argument double-quoted-argument rc-quote' \
    '#FF5555' 'unknown-token' \
    '#F8F8F2' 'command-substitution-delimiter command-substitution-delimiter-unquoted process-substitution-delimiter dollar-quoted-argument dollar-double-quoted-argument assign named-fd numeric-fd path path_prefix globbing redirection arg0 default'
  do
    for token in ${=tokens}; do
      ZSH_HIGHLIGHT_STYLES[$token]="fg=$color"
    done
  done
}
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#50FA7B,italic'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=#FFB86C,italic'

ZSH_THEME="powerlevel10k/powerlevel10k"
# zsh-completions is not a real plugin: its completions go on fpath before compinit.
fpath+=("${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src")

# Order matters: syntax-highlighting wraps the widgets defined before it,
# and history-substring-search must load after syntax-highlighting.
plugins=(
  git
  you-should-use
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-history-substring-search
)

source "$ZSH/oh-my-zsh.sh"
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

setopt EXTENDED_HISTORY

alias cls='clear'
alias glg="g log --graph --decorate --all --abbrev-commit --date=relative --color --pretty=format:'%C(bold yellow)%h%C(reset) %C(green)%ar%C(reset) %C(bold blue)%d%C(reset)%n  %s %C(dim white)– %an%C(reset)'"
alias glom="g log --format=%s"

enter-vi-normal-mode() { zle vi-cmd-mode; }
zle -N enter-vi-normal-mode

# Accept the whole autosuggestion and put the cursor at the end of the line.
autosuggest-accept-full() {
  zle autosuggest-accept
  CURSOR=${#BUFFER}
}
zle -N autosuggest-accept-full
ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(autosuggest-accept-full)

bindkey -v
bindkey -M viins 'jk' enter-vi-normal-mode
() {
  local keymap
  for keymap in viins vicmd; do
    bindkey -M $keymap '^[a' autosuggest-accept
    bindkey -M $keymap '^A' autosuggest-accept
    bindkey -M $keymap '^Y' autosuggest-accept-full
    bindkey -M $keymap '^[[A' history-substring-search-up
    bindkey -M $keymap '^[[B' history-substring-search-down
    bindkey -M $keymap '^[OA' history-substring-search-up
    bindkey -M $keymap '^[OB' history-substring-search-down
  done
}
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down
