if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export EDITOR='nvim'
() {
  local purple='38;2;189;147;249' pink='38;2;255;121;198' cyan='38;2;139;233;253' green='38;2;80;250;123'
  local yellow='38;2;241;250;140' red='38;2;255;85;85' fg='38;2;248;248;242' comment='38;2;98;114;164'
  local style keys key colors=()
  for style keys in \
    "1;$purple" 'di' \
    "1;4;$purple" 'mp' \
    "$purple" 'da ur gr tr gm' \
    "$pink" 'uw gw tw oc su sf in im gt' \
    "1;$pink" 'vi' \
    "$cyan" 'uu ux ue gx tx ln lp bl mu' \
    "1;$cyan" 'lo' \
    "$green" 'sn sb df ds do ga Gm Gc' \
    "1;$green" 'ex cr' \
    "$yellow" 'pi sp cm gv Go Gd' \
    "1;$yellow" 'bd cd sc' \
    "1;4;$yellow" 'bu' \
    "$red" 'or cc co gd gc' \
    "1;$red" 'so lc lm' \
    "$fg" 'fi gu' \
    "$comment" 'xx tm gi'
  do
    for key in ${=keys}; do colors+=("$key=$style"); done
  done
  export EZA_COLORS=${(j.:.)colors}
}

typeset -U path
path=(~/.local/bin $path)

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

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME='powerlevel10k/powerlevel10k'
HIST_STAMPS='%F %T'
plugins=(
  git
  you-should-use
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-history-substring-search
)
fpath+=("${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-completions/src")

source "$ZSH/oh-my-zsh.sh"
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

alias cls='clear'

alias glg="g log --graph --decorate --all --abbrev-commit --date=relative --color --pretty=format:'%C(bold yellow)%h%C(reset) %C(green)%ar%C(reset) %C(bold blue)%d%C(reset)%n  %s %C(dim white)– %an%C(reset)'"
alias glom='g log --format=%s'

alias ls='LS_COLORS= eza --icons --color=auto --group-directories-first'
alias ll='ls -l'
alias la='ls -a'

if (( $+commands[bat] )); then
  alias cat='bat --paging=never'
  alias less='bat --paging=always'
fi

unalias tree treea treel 2>/dev/null
_eza_tree() {
  local flags=$1; shift
  local -a level
  if [[ $1 == -n ]]; then
    if [[ $2 != <-> ]]; then
      print -u2 "$funcstack[2]: -n needs a number, e.g. $funcstack[2] -n 2"
      return 2
    fi
    level=(--level=$2)
    shift 2
  fi
  LS_COLORS= eza --tree ${=flags} --icons --color=auto --group-directories-first --sort=name $level "$@"
}
tree()  { _eza_tree ''  "$@"; }
treea() { _eza_tree -a "$@"; }
treel() { _eza_tree -l "$@"; }
compdef _eza tree treea treel

cdf() {
  local dir
  dir=$(fd --type d --hidden --exclude .git | fzf --height 40% --reverse) && cd -- "$dir"
}

autosuggest-accept-full() {
  zle autosuggest-accept
  CURSOR=${#BUFFER}
}
zle -N autosuggest-accept-full
ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(autosuggest-accept-full)

yazi-widget() {
  local tmp cwd hook
  tmp="$(mktemp -t yazi-cwd.XXXXXX)"
  yazi --cwd-file="$tmp" </dev/tty >/dev/tty
  cwd="$(<"$tmp")"
  rm -f -- "$tmp"
  if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
    cd -- "$cwd"
    for hook in $precmd_functions; do
      $hook
    done
  fi
  zle reset-prompt
}
zle -N yazi-widget

bindkey -v
bindkey -M viins 'jk' vi-cmd-mode
() {
  local keymap
  for keymap in viins vicmd; do
    bindkey -M $keymap '^[a'  autosuggest-accept
    bindkey -M $keymap '^A'   autosuggest-accept
    bindkey -M $keymap '^Y'   autosuggest-accept-full
    bindkey -M $keymap '^E'   yazi-widget
    bindkey -M $keymap '^[[A' history-substring-search-up
    bindkey -M $keymap '^[OA' history-substring-search-up
    bindkey -M $keymap '^[[B' history-substring-search-down
    bindkey -M $keymap '^[OB' history-substring-search-down
  done
}
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down
