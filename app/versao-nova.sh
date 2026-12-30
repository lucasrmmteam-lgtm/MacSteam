#!/bin/bash
# Mostra a versão publicada no GitHub se ela for mais nova que a informada. Uso: versao-nova.sh 1.2.0
# Sem internet ou com resposta estranha, não mostra nada: a Steam tem de abrir do mesmo jeito.
nova=$(curl -sS --proto '=https' --max-time 3 -o /dev/null -w '%{redirect_url}' https://github.com/macsteamapp/MacSteam/releases/latest 2>/dev/null)
nova=${nova##*/tag/v}
[[ $nova =~ ^[0-9]+(\.[0-9]+)+$ ]] || exit 0
[ "$nova" != "$1" ] && [ "$(printf '%s\n' "$1" "$nova" | sort -V | tail -n 1)" = "$nova" ] && echo "$nova"
exit 0
