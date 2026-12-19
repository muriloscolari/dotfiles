#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Carrega o ble.sh (autosuggestions, syntax highlighting e autocomplete avançado)
if [ -r /run/current-system/sw/share/blesh/ble.sh ]; then
  source -- /run/current-system/sw/share/blesh/ble.sh --noattach
fi


alias ns="nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history"

# Histórico mais esperto
shopt -s histappend
shopt -s checkwinsize
shopt -s cdspell
shopt -s autocd
HISTCONTROL=ignoredups:erasedups
HISTSIZE=50000
HISTFILESIZE=50000

# Aliases bonitos e práticos
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --icons=auto --group-directories-first --git'
  alias la='eza -lha --icons=auto --group-directories-first --git'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
else
  alias ls='ls --color=auto'
fi
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

if command -v bat >/dev/null 2>&1; then
  alias batp='bat --paging=never'
fi

# FZF (Ctrl+R histórico, Ctrl+T arquivos, Alt+C pastas)
export FZF_DEFAULT_OPTS="--height 45% --layout=reverse --border --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#cba6f7,fg:#cdd6f4,header:#cba6f7,info:#cba6f7,pointer:#f5e0dc,marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#cba6f7"
if command -v fd >/dev/null 2>&1; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi

# Zoxide (cd inteligente: use `z nome-da-pasta`)
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash)"
fi

# PATHs e ambientes do usuário
[ -r "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
export PATH="$PATH:$HOME/.lmstudio/bin:$HOME/.local/bin"

# Prompt Starship (tema Catppuccin Mocha / roxo)
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
else
  PS1='[\u@\h \W]\$ '
fi

# Integração FZF + ble.sh (precisa ficar no final)
if [[ ${BLE_VERSION-} ]]; then
  ble-import -d integration/fzf-completion
  ble-import -d integration/fzf-key-bindings
  # Estilo das sugestões fantasma e menu de autocomplete
  ble-face -s auto_complete 'fg=242,italic'
  ble-face -s region 'bg=60,fg=255'
  ble-face -s syntax_command 'fg=141'
  ble-face -s command_builtin 'fg=117'
  ble-face -s syntax_error 'fg=203,underline'
  ble-face -s command_function 'fg=183'
  ble-face -s filename_directory 'fg=116,underline'
  # Desativa o modo/aviso MULTILINE do ble.sh (Enter sempre executa como no Bash normal)
  bleopt keymap_emacs_mode_string_multiline=
  function blerc/emacs-load-hook {
    ble-bind -f 'C-m' accept-line
    ble-bind -f 'RET' accept-line
  }
  blehook/eval-after-load keymap_emacs blerc/emacs-load-hook
  ble-attach
elif command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --bash 2>/dev/null)" || true
fi

