#!/usr/bin/env zsh

function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd <"$tmp"
  [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# Auto create new tmux session when can't attach to existing one
function tmuxa() {
  local session=$(tmux list-sessions -F "#{session_id}" 2>/dev/null | head -n1)

  if [ -z "$session" ]; then
    tmux new-session
    return
  fi

  tmux attach-session -t "$session"
}

function 7z-smallfiles() {
  local name="$(basename "${1%/}")"
  tar -cf - "$name" | 7z a -si"$name".tar -t7z -mx=9 -m0=lzma2 -md=1536m -mfb=273 -ms=on -mmt=off "$name".7z
}

function tcode() {
  tmux new-session \; \
    split-window -h -p 35 \; \
    select-pane -t 1 \; \
    split-window -v -p 40 \; \
    select-pane -t 0 \; \
    send-keys -t 0 "nvim ./" C-m
}

function tpy() {
  tmux new-session \; \
    split-window -h -p 35 \; \
    send-keys -t 1 "source ./.venv/bin/activate && clear" C-m \; \
    select-pane -t 1 \; \
    split-window -v -p 40 \; \
    send-keys -t 2 "source ./.venv/bin/activate && clear" C-m \; \
    select-pane -t 0 \; \
    send-keys -t 0 "source ./.venv/bin/activate" C-m \; \
    send-keys -t 0 "nvim ./" C-m
}

function bentopdf() {
  echo " > Open http://localhost:3000 to access BentoPDF"

  podman network create --internal no-internet-bentopdf

  (sleep 1 && xdg-open http://localhost:3000 >/dev/null 2>&1) &
  disown

  podman run --rm \
    --network no-internet-bentopdf \
    -p 127.0.0.1:3000:8080 \
    --security-opt=no-new-privileges \
    ghcr.io/alam00000/bentopdf-simple:latest

  podman network remove no-internet-bentopdf
}

function excalidraw() {
  echo " > Open http://localhost:5000 to access Excalidraw"

  podman network create --internal no-internet-excalidraw

  (sleep 1 && xdg-open http://localhost:5000 >/dev/null 2>&1) &
  disown

  podman run --rm \
    --network no-internet-excalidraw \
    --security-opt=no-new-privileges \
    -p 127.0.0.1:5000:80 \
    --name excalidraw \
    excalidraw/excalidraw:latest

  podman network remove no-internet-excalidraw
}

function clang-format-recursive() {
  find "${1:-.}" \
    -type d \( -iname 'build' -o -iname 'debug' -o -iname 'release' \) -prune -o \
    -type f \( \
    -iname '*.c' -o \
    -iname '*.h' -o \
    -iname '*.cpp' -o \
    -iname '*.hpp' \
    \) -print0 | xargs -0 clang-format --verbose -i
}

# SOURCE: https://github.com/ohmyzsh/ohmyzsh/blob/master/plugins/git/git.plugin.zsh
# Get the default branch name from common branch names or fallback to remote HEAD
function git_main_branch() {
  command git rev-parse --git-dir &>/dev/null || return
  
  local remote ref
  
  for ref in refs/{heads,remotes/{origin,upstream}}/{main,trunk,mainline,default,stable,master}; do
    if command git show-ref -q --verify $ref; then
      echo ${ref:t}
      return 0
    fi
  done
  
  # Fallback: try to get the default branch from remote HEAD symbolic refs
  for remote in origin upstream; do
    ref=$(command git rev-parse --abbrev-ref $remote/HEAD 2>/dev/null)
    if [[ $ref == $remote/* ]]; then
      echo ${ref#"$remote/"}; return 0
    fi
  done

  # If no main branch was found, fall back to main but return error
  echo main
  return 1
}

function windows() {
  local id
  id=$(sudo efibootmgr | awk '/Windows Boot Manager/ {gsub(/\*/, "", $1); sub(/^Boot/, "", $1); print $1; exit}')
  if [[ -z "$id" ]]; then
    echo "Couldn't find Windows Boot Manager"
    return 1
  fi
  echo "Rebooting to Windows (Boot$id)..."
  sudo efibootmgr -n "$id" && systemctl reboot
}

function hotspot-on() {
  nmcli connection up Hotspot || exit $?

  local SSID="$(nmcli -g 802-11-wireless.ssid connection show Hotspot)"
  local PASS="$(nmcli -s -g 802-11-wireless-security.psk connection show Hotspot)"

  echo "SSID: $SSID"
  echo "Password: $PASS"

  if command -v qrencode >/dev/null 2>&1; then
    echo
    qrencode -t ansiutf8 "WIFI:T:WPA;S:${SSID};P:${PASS};;"
  fi
}

yt-dlpaudio() {
  yt-dlp -f "ba/b" -x \
    --yes-playlist \
    --embed-metadata \
    --embed-thumbnail \
    --convert-thumbnails jpg \
    --parse-metadata "%(playlist_index|)s:%(track_number)s" \
    --download-archive "ytaudio-archive.txt" \
    -o '%(playlist_title&{}/|)s%(playlist_index&{} - |)s%(title)s [%(id)s].%(ext)s' \
    "$1"
}
