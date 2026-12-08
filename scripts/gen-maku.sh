#!/bin/sh
# Writes maku/index.html and maku/install.ps1 from the cli/ scripts. They are
# the same installers served on cli.maku.ai: they download from dist.maku.ai,
# always install the maku command, and name maku in what they print.
# Cloudflare Pages serves the files as they are committed, so run this after
# changing a cli/ script and commit the result; scripts/check.sh fails when
# the committed copy is stale.
#
#   scripts/gen-maku.sh [out-dir]    out-dir defaults to maku
set -eu
cd "$(dirname "$0")/.."
OUT=${1:-maku}
mkdir -p "$OUT"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# edit <count> <sed script>: applies the script to $TMP/work, and fails
# unless it changed exactly <count> lines. An edit that stops matching after
# a cli/ script changes must not pass unnoticed.
edit() {
  sed "$2" "$TMP/work" > "$TMP/next"
  n=$(diff "$TMP/work" "$TMP/next" | grep -c '^>' || true)
  if [ "$n" != "$1" ]; then
    echo "gen-maku: $SRC: expected $1 changed lines, got $n, from: $2" >&2
    exit 1
  fi
  mv "$TMP/next" "$TMP/work"
}

SRC=cli/index.html
cp "$SRC" "$TMP/work"
# The manifest lists dist.inference.sh download urls; the same files are on
# dist.maku.ai.
edit 1 "s#| grep -o 'https\[^\"\]\*' | head -n 1\$#& | sed 's|^https://dist[.]inference[.]sh/|https://dist.maku.ai/|'#"
edit 2 '/^ *MANIFEST_URL=/s#https://dist\.inference\.sh/#https://dist.maku.ai/#'
# A pinned version from before the maku alias still gets the command.
edit 1 '/^# >>> shared alias-names/i\
case " $ALIASES " in *" maku "*) ;; *) ALIASES="$ALIASES maku" ;; esac'
edit 1 "s#^echo \"run 'inferencesh' or aliases: \$ALIAS_LIST\"\$#echo \"run 'maku login' to get started\"#"
edit 1 's#https://cli\.inference\.sh/install\.ps1#https://cli.maku.ai/install.ps1#'
cp "$TMP/work" "$OUT/index.html"

SRC=cli/install.ps1
cp "$SRC" "$TMP/work"
edit 1 '1s/^# belt installer/# maku installer/'
edit 1 's#https://cli\.inference\.sh/install\.ps1#https://cli.maku.ai/install.ps1#'
edit 2 '/^  "https:\/\/dist\.inference\.sh\/cli\//s#https://dist\.inference\.sh/#https://dist.maku.ai/#'
edit 1 "s#-Uri \$build\.url -OutFile#-Uri (\$build.url -replace '^https://dist\\\\.inference\\\\.sh/', 'https://dist.maku.ai/') -OutFile#"
edit 1 's#^  foreach ($name in ($names | Select-Object -Unique)) {$#  foreach ($name in (($names + "maku") | Select-Object -Unique)) {#'
edit 1 "s#run 'belt login'#run 'maku login'#"
cp "$TMP/work" "$OUT/install.ps1"
