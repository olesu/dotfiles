# load antidote
zstyle ":antidote:bundle" file "${ZSH_CONFIG_DIR}/zsh_plugins.txt"
zstyle ":antidote:static" file "${ZDOTDIR:-$HOME}/.zsh_plugins.zsh"
source "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/antidote/share/antidote/antidote.zsh"
antidote load

# ohmyzsh eza plugin
zstyle ':omz:plugins:eza' 'git-status' yes
zstyle ':omz:plugins:eza' 'icons' yes
zstyle ':omz:plugins:eza' 'hyperlink' yes

# ohmyzsh colorize plugins
export ZSH_COLORIZE_TOOL=chroma
export ZSH_COLORIZE_STYLE=catppuccin-mocha
export ZSH_COLORIZE_CHROMA_FORMATTER=terminal16m

# zoxide
eval "$(zoxide init zsh)"

# Emacs key bindings
bindkey -e
autoload -Uz add-zsh-hook

set_tab_title() {
  local clean_title=$(printf '%s' "$1" \
    | sed 's/\x1b\[[0-9;]*m//g' \
    | tr -d '\n' \
    | sed 's/on \xee\x82\xa0 /(/g')
  # Close the parenthesis if a branch was present
  [[ "$clean_title" == *"("* ]] && clean_title="${clean_title})"
  printf '\e]0;%s\a\e]1;%s\a' "$clean_title" "$clean_title"
}

_tab_precmd() {
  local dir=$(starship module directory)
  local git=$(starship module git_branch)
  set_tab_title "${dir}${git}"
}

_tab_preexec() {
  local cmd="${1%% *}"
  case "$cmd" in
    agy)
      local branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
      set_tab_title "✦ ${PWD:t}${branch:+ ($branch)}"
      ;;
    *)
      set_tab_title "${PWD:t}: ${cmd}"
      ;;
  esac
}

add-zsh-hook precmd _tab_precmd
add-zsh-hook preexec _tab_preexec
