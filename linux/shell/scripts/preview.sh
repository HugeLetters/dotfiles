#!/bin/sh
# Screenshot the shell without touching the running session: a headless sway is the
# display, while niri's socket and the session bus still feed it real data.
# Needs sway and grim. Run from inside the niri session (or with NIRI_SOCKET set).
#
#   scripts/preview.sh out.png                      # bar only
#   scripts/preview.sh out.png "controlcenter toggle" "theme set light"
#
# Each extra argument is one `qs ipc call` before the shot. The shell's notification
# server stays silent here if another daemon (mako) holds the name.
set -eu
out=$(realpath -m "${1:?usage: preview.sh out.png [ipc call ...]}")
shift
dir=$(cd "$(dirname "$0")/.." && pwd)
qs=$(command -v qs || echo "$HOME/.local/opt/quickshell/bin/qs")
tmp=$(mktemp -d)
trap 'kill $qs_pid $sway_pid 2>/dev/null; rm -rf "$tmp"' EXIT

printf 'output HEADLESS-1 resolution 1920x1080 bg #3b4b5a solid_color\nexec echo $WAYLAND_DISPLAY > %s/display\n' "$tmp" > "$tmp/sway.conf"
env -u WAYLAND_DISPLAY -u DISPLAY WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
    sway -c "$tmp/sway.conf" > "$tmp/sway.log" 2>&1 &
sway_pid=$!
sleep 2
export WAYLAND_DISPLAY="$(cat "$tmp/display")"

"$qs" -p "$dir" > "$tmp/qs.log" 2>&1 &
qs_pid=$!
sleep 4
for call in "$@"; do
    # shellcheck disable=SC2086
    "$qs" -p "$dir" ipc call $call
done
sleep 2
grim "$out"
grep -E "WARN|ERROR" "$tmp/qs.log" | grep -v -e MESA -e notifications || true
echo "$out"
