#!/bin/bash
# Gera MacSteam.app e MacSteam.dmg. Uso: app/montar.sh versao pasta-de-saida
set -euo pipefail
VERSAO=$1; SAIDA=$2
cd "$(dirname "$0")/.."
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
APP="$TMP/dmg/MacSteam.app"; PLIST="$APP/Contents/Info.plist"; R="$APP/Contents/Resources"
mkdir -p "$TMP/dmg" "$TMP/i.iconset" "$SAIDA"

osacompile -o "$APP" app/MacSteam.applescript
install -m 755 instalar.sh app/versao-nova.sh "$R/"

sips -s format png app/icone.svg --out "$TMP/icone.png" >/dev/null
for t in 16 32 128 256 512; do
  sips -z $t $t "$TMP/icone.png" --out "$TMP/i.iconset/icon_${t}x$t.png" >/dev/null
  sips -z $((t * 2)) $((t * 2)) "$TMP/icone.png" --out "$TMP/i.iconset/icon_${t}x$t@2x.png" >/dev/null
done
iconutil -c icns "$TMP/i.iconset" -o "$R/applet.icns"
# O macOS prefere o ícone padrão do Assets.car, se ele existir.
rm -f "$R/Assets.car"; plutil -remove CFBundleIconName "$PLIST" 2>/dev/null || true

plutil -replace CFBundleIdentifier -string io.github.macsteamapp.macsteam "$PLIST"
plutil -replace CFBundleShortVersionString -string "$VERSAO" "$PLIST"
plutil -replace CFBundleVersion -string "$VERSAO" "$PLIST"
plutil -replace LSMinimumSystemVersion -string 14.6 "$PLIST"
plutil -remove LSMinimumSystemVersionByArchitecture "$PLIST" 2>/dev/null || true
# O osacompile pede câmera, fotos etc. por padrão; este app não usa nada disso.
plutil -convert json -o - "$PLIST" | grep -oE 'NS[A-Za-z]+UsageDescription' | sort -u | while IFS= read -r chave; do plutil -remove "$chave" "$PLIST"; done
# O osacompile marca o app para a versão do macOS de quem monta; aqui vale a partir do 14.6.
EXE="$APP/Contents/MacOS/applet"
lipo "$EXE" -thin arm64 -output "$TMP/arm64"
vtool -set-build-version macos 14.6 14.6 -replace -output "$EXE" "$TMP/arm64" 2>/dev/null
chmod 755 "$EXE"
xattr -cr "$APP"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"

ln -s /Applications "$TMP/dmg/Applications"
hdiutil create -quiet -ov -volname MacSteam -srcfolder "$TMP/dmg" -format UDZO "$SAIDA/MacSteam.dmg"
rm -rf "$SAIDA/MacSteam.app"; ditto "$APP" "$SAIDA/MacSteam.app"
