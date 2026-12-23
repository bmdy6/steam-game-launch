#!/bin/bash
set -eu
cd "$(dirname "$0")"
[[ $# == 4 && -n "$4" && "$4" != */* ]] || { echo 'shortcut.sh APP DEPOT EXE TITLE'; exit 1; }
./play.sh check "$1" "$2" "$3"
mkdir -p "$HOME/Applications"
dest="$HOME/Applications/$4.app"
[[ ! -e "$dest" && ! -L "$dest" ]] || { echo 'Shortcut exists'; exit 1; }
osacompile -o "$dest" -e 'do shell script "/bin/bash " & quoted form of POSIX path of (path to resource "start.sh") & " </dev/null >/dev/null 2>&1 &"'
res="$dest/Contents/Resources"
cp play.sh "$res/"
cat >"$res/start.sh" <<'SH'
cd "$(dirname "$0")" || exit 1
if ! pgrep -x steam_osx >/dev/null; then
  open -g -a Steam
  sleep 20
fi
SH
printf 'exec /bin/bash play.sh play %q %q %q >>"$HOME/Library/Logs/steam-game-%s.log" 2>&1\n' "$1" "$2" "$3" "$1" >>"$res/start.sh"
codesign --force --sign - "$dest"
codesign --verify "$dest"
