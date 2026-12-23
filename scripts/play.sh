#!/bin/bash
set -eu
fail() { echo "$*" >&2; exit 1; }
usage='play.sh inspect | console APP DEPOT | steam APP | check|play APP DEPOT EXE | local APP DIRECTORY EXE'
mode=${1:-}
app=${2:-}
source_dir=${3:-}
exe=${4:-}
steam="$HOME/Library/Application Support/Steam"
mac="$steam/Steam.AppBundle/Steam/Contents/MacOS"
shopt -s nullglob
tools=("$steam"/compatibilitytools.d/protonish-highball-*/run)
if [[ "$mode" == inspect ]]; then
  echo "Highball runners: ${#tools[@]}"
  for item in "${tools[@]}"; do basename "$(dirname "$item")"; done
  for file in "$steam"/steamapps/appmanifest_*.acf; do
    awk -F'"' '$2=="appid"{id=$4} $2=="name"{print id,$4}' "$file"
  done
  for dir in "$mac"/steamapps/content/app_*/depot_* "$steam"/steamapps/content/app_*/depot_*; do
    echo "$(basename "$(dirname "$dir")")/$(basename "$dir")"
  done
  exit 0
fi
[[ "$app" =~ ^[1-9][0-9]*$ ]] || fail "$usage"
case "$mode" in
 steam) exec open -g "steam://run/$app" ;;
 console|check|play)
   [[ "$source_dir" =~ ^[1-9][0-9]*$ ]] || fail "$usage"
   if [[ "$mode" == console ]]; then
     echo "download_depot $app $source_dir"
     exec open -g -a Steam steam://open/console
   fi
   rel="steamapps/content/app_$app/depot_$source_dir"
   game="$mac/$rel"
   if [[ ! -d "$game" ]]; then game="$steam/$rel"; fi ;;
 local) [[ "$source_dir" == /* ]] || fail "$usage"; game="$source_dir" ;;
 *) fail "$usage" ;;
esac
[[ "$exe" == *.exe && "$exe" != */* && "$exe" != *\\* && "$exe" != -* ]] || fail 'Expected an exe filename'
[[ -f "$game/$exe" && ! -L "$game/$exe" ]] || fail 'Missing game file. Verify depot completion and filename.'
[[ -d "$mac" ]] || fail 'Steam client missing'
[[ ${#tools[@]} == 1 ]] || fail 'Need exactly one configured Proton-ish Highball runner'
[[ -x "${tools[0]}" ]] || fail 'Runner unavailable'
data="$steam/steamapps/compatdata/$app"
if [[ "$mode" == check ]]; then echo "Ready: $app / $exe"; exit 0; fi
pgrep -x steam_osx >/dev/null || fail 'Start Steam and sign in first'
if ps -ax -o comm= | grep -Fiq -e "\\$exe" -e "/$exe"; then
  echo 'Already running'; exit 0
fi
mkdir -p "$data"
export SteamAppId="$app" SteamGameId="$app" STEAM_COMPAT_APP_ID="$app"
export STEAM_COMPAT_CLIENT_INSTALL_PATH="$mac" STEAM_COMPAT_DATA_PATH="$data" STEAM_COMPAT_INSTALL_PATH="$game"
cd "$game"
exec "${tools[0]}" waitforexitandrun "$PWD/$exe"
