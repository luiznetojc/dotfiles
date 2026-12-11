# =========================
# PATHS
# =========================
# -U: sem entradas duplicadas no PATH/fpath, mesmo que algo adicione de novo
typeset -U path fpath

path=(
  $HOME/.local/bin
  $HOME/.antigravity-ide/antigravity-ide/bin
  $HOME/.antigravity/antigravity/bin
  $HOME/.codeium/windsurf/bin
  /opt/homebrew/opt/libpq/bin
  /opt/homebrew/bin
  $path
  $HOME/.dotnet/tools
  $HOME/.lmstudio/bin
)

# Completions extras precisam estar no fpath ANTES do compinit (oh-my-zsh)
fpath=($HOME/.zsh/completions $fpath)

# Mostrar PATH em linhas (útil para debug)
alias path='print -l $path'

# =========================
# OH MY ZSH
# =========================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""   # prompt é o Starship

# Ordem importa: fzf-tab antes dos que embrulham widgets; syntax-highlighting por último
plugins=(
  git
  fzf
  fzf-tab
  zsh-completions
  copypath
  copyfile
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# =========================
# COMPLETION CORE
# =========================
zstyle ':completion:*' menu no   # o menu é o fzf-tab
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose yes
zstyle ':completion:*:descriptions' format '[%d]'   # fzf-tab usa isso como nome do grupo (sem %F)
zstyle ':completion:*:messages' format ' %F{purple} -- %d --%f'
zstyle ':completion:*:warnings' format ' %F{red}-- no matches found --%f'
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# =========================
# FZF (carregado pelo plugin 'fzf' do oh-my-zsh)
# =========================
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
# Ctrl+T: arquivos, com preview
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :200 {}'"
# Alt+C: pastas, com preview em árvore
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --icons --color=always {}'"
# Ctrl+R fica com o Atuin

# =========================
# FZF-TAB (COMPLETION BONITA)
# =========================
zstyle ':fzf-tab:*' switch-group ',' '.'
zstyle ':fzf-tab:complete:*' fzf-preview '
  if [ -d $realpath ]; then
    eza --tree --level=2 --icons --color=always $realpath
  elif [ -f $realpath ]; then
    bat --style=numbers --color=always --line-range :200 $realpath
  fi
'
# Ajuda no TAB: painel com tldr/man do comando, subcomando ou flag selecionada
_ftb_help="zsh ${${(%):-%x}:A:h}/ftb-help.zsh"
zstyle ':fzf-tab:complete:-command-:*' fzf-preview "$_ftb_help cmd \$word"              # gi<TAB>
zstyle ':fzf-tab:complete:*:argument-1' fzf-preview "$_ftb_help sub \$word \${words[@]}"  # git <TAB>
zstyle ':fzf-tab:complete:*:options' fzf-preview "$_ftb_help flag \$word \${words[@]}"   # ls --<TAB>
# Variáveis ($PA<TAB>) e processos (kill <TAB>)
zstyle ':fzf-tab:complete:(-parameter-|-brace-parameter-|export|unset):*' fzf-preview 'echo ${(P)word}'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview '[[ $group == "[process ID]" ]] && ps -p $word -o command= -ww'
zstyle ':completion:*:*:*:*:processes' command 'ps -u $USER -o pid,user,comm -w -w'
# Tamanho do painel de preview
zstyle ':fzf-tab:*' fzf-min-height 20
# Linha em branco entre o prompt e a lista, borda arredondada e preview à direita
zstyle ':fzf-tab:*' fzf-flags --margin=1,0,0,0 --border=rounded --preview-window=right:55%:wrap
zstyle ':fzf-tab:*' prefix ''   # tira o '·' antes de cada item

# =========================
# AUTOSUGGESTIONS / ATUIN / THEFUCK / ZOXIDE
# =========================
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#666"   # → aceita a sugestão (padrão do plugin)

[ -f ~/.atuin-init.zsh ] && source ~/.atuin-init.zsh
[ -f ~/.thefuck-init.zsh ] && source ~/.thefuck-init.zsh
[ -f ~/.zoxide-init.zsh ] && source ~/.zoxide-init.zsh   # define z e zi
alias zz='zi'

# Seta ↑/↓ busca histórico pelo prefixo digitado
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# Option+←/→ pula palavra
bindkey '^[[1;3D' backward-word
bindkey '^[[1;3C' forward-word

# =========================
# HISTORY / OPÇÕES
# =========================
HISTSIZE=100000
SAVEHIST=100000
HISTFILE=$HOME/.zsh_history

setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY        # !! e afins mostram o comando antes de rodar
setopt AUTO_CD            # digitar só o nome da pasta entra nela

# =========================
# ALIASES
# =========================
alias ls="eza --icons --group-directories-first"
alias ll="eza -lh --icons --group-directories-first --git"
alias la="eza -a --icons --group-directories-first"
alias lla="eza -lah --icons --group-directories-first --git"
alias cat="bat --paging=never"
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias reload="exec zsh"

alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'

alias ff="fzf"
alias fedit='${EDITOR:-nvim} "$(fd --type f | fzf)"'

# Matar processo escolhendo no fzf (SIGTERM; use `fkill -9` para forçar)
fkill() {
  local pids
  pids=$(ps -eo pid,user,%cpu,%mem,command | sed 1d | fzf -m --header='Tab: marcar vários' | awk '{print $1}')
  [ -n "$pids" ] && echo "$pids" | xargs kill "${@:--TERM}"
}

# cd em qualquer subpasta via fzf
fcd() {
  local dir
  dir=$(fd --type d --hidden --exclude .git | fzf --preview 'eza --tree --level=2 --icons --color=always {}') && cd "$dir"
}

alias tldr="tldr -L en"

# Clipboard: mesmo nome no Mac e no Linux (Wayland)
if [[ "$OSTYPE" == darwin* ]]; then
  alias copy='pbcopy' paste='pbpaste'
elif command -v wl-copy >/dev/null; then
  alias copy='wl-copy' paste='wl-paste'
fi

# Instalador de apps (.tar/.zip/.AppImage) — só Linux, ver scripts/app-install.sh
if command -v app-install >/dev/null; then
  alias inst="app-install" instalar="app-install"
fi

# =========================
# GIT / DOCKER / K8S HELPERS
# =========================
alias g='git'
alias gst='git status -sb'
alias ga='git add'
alias gc='git commit'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gp='git push'
alias gl='git log --oneline --graph --decorate --all'

gcof() {
  local branch
  branch=$(git branch --all | sed "s/^[* ] //g" | fzf) || return
  git checkout "$(echo "$branch" | sed "s#remotes/[^/]*/##")"
}

alias d='docker'
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dlogs='docker logs -f'
alias dstopall='docker stop $(docker ps -q)'

alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kga='kubectl get all'
alias kctx='kubectl config get-contexts'
alias kusethis='kubectl config use-context'

# =========================
# FUNCTIONS
# =========================
mkcd() { mkdir -p "$1" && cd "$1"; }

cproj() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "Not a git repo"; return 1; }
  cd "$root"
}

frg() {
  local file
  file=$(rg --files | fzf --preview 'bat --style=numbers --color=always --line-range :200 {}') || return
  ${EDITOR:-nvim} "$file"
}

# =========================
# COMPLETIONS EXTRAS
# =========================
# Angular CLI: gere uma vez com `ng completion script > ~/.ng-completion.sh`
[ -f "$HOME/.ng-completion.sh" ] && source "$HOME/.ng-completion.sh"

# Google Cloud SDK
[ -f "$HOME/google-cloud-sdk/path.zsh.inc" ] && source "$HOME/google-cloud-sdk/path.zsh.inc"
[ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ] && source "$HOME/google-cloud-sdk/completion.zsh.inc"

# =========================
# NVM (LAZY LOAD)
# =========================
export NVM_DIR="$HOME/.nvm"

lazy_load_nvm() {
  unset -f nvm node npm npx
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
}
nvm() { lazy_load_nvm; nvm "$@"; }
node() { lazy_load_nvm; node "$@"; }
npm() { lazy_load_nvm; npm "$@"; }
npx() { lazy_load_nvm; npx "$@"; }

# =========================
# EDITOR / IDIOMA
# =========================
export EDITOR="nvim"
export VISUAL="nvim"
export LANG=en_US.UTF-8

# =========================
# PROMPT / TERMINAL
# =========================
eval "$(starship init zsh)"

# Linha em branco entre o comando digitado e a saída dele
_blank_line_before_output() { print }
autoload -Uz add-zsh-hook
add-zsh-hook preexec _blank_line_before_output

# Integração do iTerm só dentro do iTerm (Ghostty tem a própria)
if [[ "$TERM_PROGRAM" == "iTerm.app" && -e "$HOME/.iterm2_shell_integration.zsh" ]]; then
  source "$HOME/.iterm2_shell_integration.zsh"
fi

# =========================
# PROTON PASS SSH AGENT (cofre "SSH Keys")
# =========================
export PROTON_PASS_SSH_SOCK="$HOME/.ssh/proton-pass-agent.sock"
if command -v pass-cli >/dev/null 2>&1; then
  if [ ! -S "$PROTON_PASS_SSH_SOCK" ]; then
    pass-cli ssh-agent daemon start --vault-name "SSH Keys" --socket-path "$PROTON_PASS_SSH_SOCK" >/dev/null 2>&1 || true
  fi
  [ -S "$PROTON_PASS_SSH_SOCK" ] && export SSH_AUTH_SOCK="$PROTON_PASS_SSH_SOCK"
fi
