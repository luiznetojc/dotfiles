#!/usr/bin/env zsh
# Painel de ajuda do fzf-tab.  Uso: ftb-help.zsh <cmd|sub|flag> <item> <palavras da linha...>
mode=$1 item=$2; shift 2; line=("$@")
W=${FZF_PREVIEW_COLUMNS:-80}

show_man() {  # man formatado; falha se não existir
  local out; out=$(MANWIDTH=$W man "$1" 2>/dev/null | col -bx) && [[ -n $out ]] || return 1
  print -r -- "$out" | bat -l man -p --color=always
}

# Se o item é arquivo/pasta (cd <TAB>, vim <TAB>), mostra o conteúdo
if [[ -n $realpath && -e $realpath ]]; then
  if [[ -d $realpath ]]; then eza --tree --level=2 --icons --color=always "$realpath"
  else bat --style=numbers --color=always --line-range :200 "$realpath"; fi
  exit
fi

case $mode in
  cmd)   # nome de comando: gi<TAB>
    tldr --color always "$item" 2>/dev/null || show_man "$item" || whence -as "$item" ;;

  sub)   # subcomando: git <TAB>, docker <TAB>
    cmd=$line[1]
    tldr --color always "$cmd-$item" 2>/dev/null \
      || show_man "$cmd-$item" \
      || { "$cmd" "$item" --help 2>&1 || "$cmd" help "$item" 2>&1 } | head -80 ;;

  flag)  # opção: ls --<TAB>, git commit -<TAB>
    flag=${item%%=*}; cmd=$line[1]; sub=$line[2]
    # pega o trecho onde a flag é definida (man da subcomando, man do comando, ou --help)
    for src in "man:$cmd-$sub" "man:$cmd" "help:$cmd $sub" "help:$cmd"; do
      case $src in
        man:*)  text=$(MANWIDTH=$W man "${src#man:}" 2>/dev/null | col -bx) ;;
        help:*) text=$(${=src#help:} --help 2>&1) ;;
      esac
      hit=$(print -r -- "$text" | grep -E -A8 -- "^[[:space:]]*(-[[:alnum:]],[[:space:]]*)?${flag}([^[:alnum:]-]|$)" | head -30)
      [[ -n $hit ]] && { print -r -- "$hit" | bat -l man -p --color=always; exit; }
    done
    echo "No docs found for $flag" ;;
esac
