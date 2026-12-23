#!/bin/bash
set -eu
cd "$(dirname "$0")"
export HOME=$(mktemp -d)
steam="$HOME/Library/Application Support/Steam"
mac="$steam/Steam.AppBundle/Steam/Contents/MacOS"
tool="$steam/compatibilitytools.d/protonish-highball-test"
game="$mac/steamapps/content/app_11/depot_22"
mkdir -p "$tool" "$game" "$HOME/bin"
touch "$game/Game Name.exe"
printf '#!/bin/bash\nexit 0\n' > "$HOME/bin/pgrep"
cat >"$tool/run" <<'RUN'
#!/bin/bash
set -eu
[[ "$1" == waitforexitandrun && "$2" == "$PWD/Game Name.exe" ]]
[[ "$SteamAppId" == 11 && "$STEAM_COMPAT_INSTALL_PATH" == "$PWD" ]]
[[ "$STEAM_COMPAT_DATA_PATH" == "$HOME/Library/Application Support/Steam/steamapps/compatdata/11" ]]
RUN
chmod +x "$tool/run" "$HOME/bin/pgrep"
export PATH="$HOME/bin:$PATH"
./play.sh check 11 22 'Game Name.exe'
./play.sh play 11 22 'Game Name.exe'
./play.sh local 11 "$game" 'Game Name.exe'
reject() { if ./play.sh check "$@" 2>/dev/null; then exit 1; fi; }
reject ../11 22 game.exe
reject 11 22 ../game.exe
reject 11 22 missing.exe
mkdir "$steam/compatibilitytools.d/protonish-highball-second"
cp "$tool/run" "$steam/compatibilitytools.d/protonish-highball-second/"
reject 11 22 'Game Name.exe'
echo 'Tests passed'
