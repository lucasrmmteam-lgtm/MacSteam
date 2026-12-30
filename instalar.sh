#!/bin/bash
# Monta um app de Mac com a Steam de Windows (Wine + D3DMetal, via Sikarugir).
# Uso: ./instalar.sh ["Nome do App"]
set -euo pipefail
{ # O bash só começa depois de ler até a chave final: download cortado não roda pela metade.

NOME="${1:-Steam Windows}"
PASTA="$HOME/Applications/Sikarugir"
APP="$PASTA/$NOME.app"

# ponytail: versões fixas com SHA-256; para atualizar, troque nome e hash juntos.
MOTOR_URL="https://github.com/Sikarugir-App/Engines/releases/download/v1.0/WS12WineSikarugir11.0_2.tar.xz"
MOTOR_SHA="647492514ed09f5e925f4a1c735ea2349586a3302ccf22ccda6ee86ff9f7d486"
MODELO="Template-1.0.31"
MODELO_URL="https://github.com/Sikarugir-App/Template/releases/download/v1.0/$MODELO.tar.xz"
MODELO_SHA="39f8d3ee1bfbb6f106cddef7a6106159b49d4ac5427e7f138f1284e7091a81f5"
STEAM_URL="https://cdn.cloudflare.steamstatic.com/client/installer/SteamSetup.exe"

passo() { printf '\n==> %s\n' "$*"; }
erro()  { printf '\nERRO: %s\n' "$*" >&2; exit 1; }

# --- Requisitos ---------------------------------------------------------
case "$NOME" in ""|.*|*/*|*:*) erro "nome de app inválido: '$NOME'";; esac
MACOS=$(sw_vers -productVersion)
IFS=. read -r MAIOR MENOR _ <<< "$MACOS.0"
[ "$MAIOR" -gt 14 ] || { [ "$MAIOR" = 14 ] && [ "$MENOR" -ge 6 ]; } || erro "precisa do macOS 14.6 ou mais novo (este é o $MACOS)."
[ "$MAIOR" -gt 14 ] || echo "AVISO: no macOS 14 ninguém testou ainda, e a Apple recomenda o 15 para jogos."
[ "$MAIOR" -lt 28 ] || echo "AVISO: o macOS 28 reduz o Rosetta, e isto pode não funcionar."
[ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ] || erro "não funciona em Mac com Intel: precisa de Apple Silicon (M1 ou mais novo)."
if ! arch -x86_64 /usr/bin/true 2>/dev/null; then
  passo "Instalando o Rosetta, da Apple (ela pede para você aceitar a licença)"
  softwareupdate --install-rosetta || true
  arch -x86_64 /usr/bin/true 2>/dev/null || erro "falta o Rosetta. Instale com: softwareupdate --install-rosetta"
fi
[ ! -e "$APP" ] || erro "já existe: $APP"
# O launcher do Sikarugir espera qualquer Wine do Mac fechar antes de encerrar.
# MACSTEAM_D3DMETAL=0 existe só para o teste no GitHub, que roda em máquina virtual.
D3D=${MACSTEAM_D3DMETAL:-1}
[ "$D3D" = 0 ] || [ "$(sysctl -n kern.hv_vmm_present 2>/dev/null)" != 1 ] || erro "não funciona em máquina virtual (o D3DMetal da Apple exige um Mac de verdade)."
! pgrep -x wineserver >/dev/null || erro "há outro programa de Windows aberto (Wine, CrossOver...). Feche-o e tente de novo."
mkdir -p "$PASTA"
LIVRE=$(df -g "$PASTA" | awk 'NR==2 {print $4}')
[ "$LIVRE" -ge 10 ] || erro "precisa de 10 GB livres, fora os jogos (há $LIVRE GB)."

caffeinate -i -w $$ &  # o Mac não dorme no meio da instalação

# --- Limpeza se algo falhar ----------------------------------------------
TMP=$(mktemp -d)
PRONTO=0; CRIADO=0
matar_wine() { "$APP/Contents/MacOS/launcher" WSS-wineserverkill >/dev/null 2>&1 || true; }
# shellcheck disable=SC2329 # chamada pelo trap
limpar() {
  set +e; trap '' INT TERM  # a limpeza vai até o fim
  if [ "$PRONTO" = 0 ] && [ "$CRIADO" = 1 ]; then
    if [ -s "$TMP/launcher.log" ]; then echo "Últimas linhas do Wine:"; tail -n 15 "$TMP/launcher.log"; fi >&2
    echo "Desfazendo a instalação incompleta..." >&2
    matar_wine; sleep 3; rm -rf "$APP"
  fi
  rm -rf "$TMP"
}
trap limpar EXIT
trap 'exit 130' INT TERM

conferir() { # arquivo sha256
  [ "$(shasum -a 256 "$1" | cut -d' ' -f1)" = "$2" ] || erro "a assinatura de ${1##*/} não confere."
}

rodar() { # segundos argumentos...: executa o app e espera ele terminar
  local limite=$1 pid i; shift
  "$APP/Contents/MacOS/launcher" "$@" >"$TMP/launcher.log" 2>&1 & pid=$!
  for ((i = 0; i < limite; i++)); do kill -0 "$pid" 2>/dev/null || { wait "$pid" || true; return 0; }; sleep 1; done
  erro "o Wine não terminou em $limite segundos."
}

# --- Montagem ---------------------------------------------------------------
passo "Baixando o Wine e o modelo de app (270 MB)"
curl -fL --proto '=https' --retry 5 --parallel --fail-early \
  -o "$TMP/motor.tar.xz" "$MOTOR_URL" \
  -o "$TMP/modelo.tar.xz" "$MODELO_URL" \
  -o "$TMP/SteamSetup.exe" "$STEAM_URL" || erro "falha ao baixar. Confira a internet e tente de novo."
conferir "$TMP/motor.tar.xz" "$MOTOR_SHA"
conferir "$TMP/modelo.tar.xz" "$MODELO_SHA"

passo "Montando $NOME.app"
tar -xf "$TMP/motor.tar.xz" -C "$TMP"
tar -xf "$TMP/modelo.tar.xz" -C "$TMP"
CRIADO=1
mv "$TMP/$MODELO.app" "$APP"
chmod 700 "$APP"  # vai guardar a sessão da Steam: só o dono pode ler
mv "$TMP/wswine.bundle" "$APP/Contents/SharedSupport/wine"

PLIST="$APP/Contents/Info.plist"
DISCO="$APP/Contents/SharedSupport/prefix/drive_c"
STEAM="$DISCO/Program Files (x86)/Steam"
ajustar() { plutil -replace "$1" "$2" "$3" "$PLIST"; }
ajustar CFBundleName -string "$NOME"
ajustar CFBundleIdentifier -string "com.SikarugirNavyWrapper.$(printf %s "$NOME" | shasum | cut -c1-12)"
ajustar D3DMETAL -integer "$D3D"
ajustar "Symlinks In User Folder" -integer 0

passo "Criando o ambiente Windows (cerca de 1 minuto)"
rodar 300 WSS-wineprefixcreate
[ -f "$DISCO/../system.reg" ] || erro "o ambiente Windows não foi criado."

# Na criação, o Sikarugir liga Mesa, Documentos etc. ao Mac; troca por pastas próprias.
find "$DISCO/users/Sikarugir" -maxdepth 1 -type l | while IFS= read -r atalho; do
  unlink "$atalho"; mkdir "$atalho"
done

passo "Instalando a Steam de Windows"
mv "$TMP/SteamSetup.exe" "$DISCO/SteamSetup.exe"
ajustar "Program Name and Path" -string "/SteamSetup.exe"
ajustar "Program Flags" -string "/S"
rodar 180
# O launcher pode voltar antes de o instalador terminar.
for ((i = 0; i < 120; i++)); do
  [ -f "$STEAM/steam.exe" ] && ! pgrep -f 'SteamSetup\.exe' >/dev/null && break
  sleep 1
done
[ -f "$STEAM/steam.exe" ] || erro "a Steam não foi instalada."
rm "$DISCO/SteamSetup.exe"
ajustar "Program Name and Path" -string "/Program Files (x86)/Steam/steam.exe"
ajustar "Program Flags" -string ""

# Sem estes dois ajustes, jogos com DLSS não oferecem a opção, que no Mac vira MetalFX.
# https://github.com/Sikarugir-App/Sikarugir/issues/314
if [ "$D3D" = 1 ]; then
  ajustar "CLI Custom Commands" -string "export D3DM_ENABLE_METALFX=1"
  # Aberto, o Wine gravaria por cima do ajuste.
  for ((i = 0; i < 30; i++)); do pgrep -x wineserver >/dev/null || break; sleep 1; done
  ! pgrep -x wineserver >/dev/null || { matar_wine; sleep 3; }
  printf '\n[System\\\\ControlSet001\\\\Services\\\\nvlddmkm\\\\NGXCore]\n"NGXPath"="C:\\\\Windows\\\\System32"\n' >> "$DISCO/../system.reg"
fi

# --- Primeira atualização da Steam ----------------------------------------
# Em conexão lenta a Steam desiste de arquivos grandes e diz que "precisa estar
# on-line". Aqui o curl baixa os pacotes que ela pediu e a Steam confere tudo.
LOG="$STEAM/logs/bootstrap_log.txt"
falhas() { if [ -f "$LOG" ]; then grep -c "Repeatedly failed" "$LOG" || true; else echo 0; fi; }
completar_pacotes() {
  mkdir -p "$STEAM/package"
  grep -oE 'https://[a-z0-9.-]+\.steamstatic\.com/[A-Za-z0-9./_-]+\.zip[A-Za-z0-9._-]*' "$LOG" | sort -u | while IFS= read -r url; do
    destino="$STEAM/package/${url##*/}"
    [ -f "$destino" ] && continue
    curl -fL --proto '=https' --retry 5 -sS -o "$TMP/pacote" "$url" && mv "$TMP/pacote" "$destino" || true
  done
}

passo "Abrindo a Steam e atualizando (alguns minutos)"
TRAVADAS=0
for tentativa in 1 2 3 4; do
  ANTES=$(falhas)
  open "$APP"
  PARADA=0
  for ((i = 0; i < 900; i++)); do
    if grep -q "Starting message loop" "$STEAM/logs/webhelper.txt" 2>/dev/null; then PRONTO=1; break; fi
    [ "$(falhas)" = "$ANTES" ] || break
    # Já baixou tudo, mas parou ao reiniciar ou ao abrir a janela. Acontece às vezes.
    if tail -n 5 "$LOG" 2>/dev/null | grep . | tail -n 1 | grep -qE "Verification complete|Shutdown"; then PARADA=$((PARADA + 1)); else PARADA=0; fi
    [ "$PARADA" -lt 120 ] || break
    sleep 1
  done
  [ "$PRONTO" = 0 ] || break
  if [ "$PARADA" -ge 120 ]; then
    TRAVADAS=$((TRAVADAS + 1))
    [ "$TRAVADAS" -lt 3 ] || erro "a Steam foi instalada, mas travou 3 vezes ao abrir. Se usa VPN, desligue e tente de novo."
    echo "A Steam travou ao abrir. Reabrindo..."
    matar_wine; sleep 5
    continue
  fi
  echo "A Steam não terminou de baixar (tentativa $tentativa). Completando os arquivos..."
  matar_wine; sleep 5
  completar_pacotes
done
[ "$PRONTO" = 1 ] || erro "a Steam não conseguiu se atualizar. Desligue a VPN e tente de novo."

passo "Pronto!"
echo "Entre na sua conta na janela da Steam e instale seus jogos."
echo "Para abrir depois: $APP"
exit 0; }
