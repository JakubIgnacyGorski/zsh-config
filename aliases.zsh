#!/usr/bin/env zsh

alias src='source ./.venv/bin/activate'
alias ssh='TERM=${TERM/xterm-kitty/xterm-256color} ssh'
alias ls='ls --color=auto'
alias joplin="$HOME/.joplin/Joplin.AppImage"
alias tx='tmuxa'
alias clang-recusive='clang-format-recursive'
alias clang-r='clang-format-recursive'

# Git aliases - source: https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git
alias gst='git status'
alias ga='git add'
alias gaa='git add --all'
alias gcmsg='git commit --message'
alias gp='git push'
alias gl='git pull'
alias gco='git checkout'
alias gcm="git checkout $(git_main_branch)"
alias gcb='git checkout -b'
alias gcl='git clone --recurse-submodules'
alias gclf='git clone --recursive --shallow-submodules --filter=blob:none --also-filter-submodules'
alias gwipe='git reset --hard HEAD && git clean -fd'
alias gsu='git submodule update'
alias gsur='git submodule update --remote --recursive'
alias gsuir='git submodule update --init --remote --recursive'
alias gdct='git describe --tags $(git rev-list --tags --max-count=1)'
alias gd='git diff'
alias gssha='git rev-parse --short HEAD'
alias gsha='git rev-parse HEAD'
alias gloglast='git --no-pager log -1 --format=%B'

alias lg='lazygit'

alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."

alias hotspot-off='nmcli connection down Hotspot'

# Due to Brave corrupting fonts some flatpak apps not work: https://github.com/flathub/org.localsend.localsend_app/issues/87#issuecomment-6972966540
alias repair-font='[[ -d "$HOME/.cache/fontconfig.bak" ]] && rm -r "$HOME/.cache/fontconfig.bak" && mv "$HOME/.cache/fontconfig" "$HOME/.cache/fontconfig.bak" && fc-cache -rf'

