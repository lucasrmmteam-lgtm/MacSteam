# MacSteam

Steam de Windows no Mac: um script que monta um app de Mac com a Steam de Windows, para tentar rodar jogos que não têm versão para Mac. É grátis, não usa máquina virtual e não tem limite de tempo.

Quem faz a parte difícil é o [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), com Wine e o D3DMetal da Apple. Este script só automatiza a montagem.

## Antes de usar

- **Risco de ban.** Jogos online com anti-cheat podem não abrir ou punir a conta. No começo de 2025, a NetEase baniu por engano jogadores de Marvel Rivals no Mac e no Linux, e [depois reverteu](https://appleinsider.com/articles/25/01/04/netease-reverses-bans-on-macos-linux-players-of-marvel-rivals). Este projeto não burla anti-cheat, e pedidos para isso não serão aceitos.
- **Nem todo jogo funciona.** Veja a lista de testados abaixo.
- **Não é isolado.** Os programas de Windows conseguem ler o disco do Mac pela unidade `Z:`. Instale só o que você confia.
- **Tem prazo.** Depende do Rosetta, que a Apple [mantém completo só até o macOS 27](https://appleinsider.com/articles/25/06/10/macos-27-will-be-the-last-operating-system-to-fully-support-rosetta-2). No macOS 28 pode parar de funcionar.
- **Não é oficial.** Sem vínculo com Valve, Apple, NetEase ou Sikarugir.

## Requisitos

- Mac com Apple Silicon (M1 ou mais novo)
- macOS 15 ou mais novo (exigência do D3DMetal da Apple)
- Um Mac de verdade: em máquina virtual o D3DMetal se recusa a abrir
- Rosetta: `softwareupdate --install-rosetta`
- 10 GB livres, fora o espaço dos jogos
- Nenhum outro programa de Windows aberto durante a instalação (Wine, CrossOver)

## Instalar

Baixe o projeto e leia o `instalar.sh` antes de rodar:

```bash
git clone https://github.com/lucasrmmteam-lgtm/MacSteam.git
cd MacSteam
./instalar.sh
```

O app fica em `~/Applications/Sikarugir/Steam Windows.app`. Para usar outro nome:

```bash
./instalar.sh "Meus Jogos"
```

Quando a Steam abrir, entre na sua conta e instale os jogos normalmente.

## Jogos testados

| Jogo | Mac | Resultado |
|---|---|---|
| Marvel Rivals | M5 Max, macOS 27.2 | Abre, entra na conta e joga online (dezembro de 2026) |

Testou outro? Abra uma issue com o jogo, o modelo do Mac, a versão do macOS e o que aconteceu.

## Problemas comuns

**"O Steam precisa estar on-line para atualizar"**
A Steam desiste de arquivos grandes quando a conexão está lenta. O script tenta completar os arquivos sozinho. Se ainda falhar, desligue a VPN e rode de novo.

**O jogo trava em "conectando-se" no primeiro login**
Aconteceu com Marvel Rivals. Feche tudo com o comando abaixo, abra o app de novo e, na tela de login, espere um ou dois minutos em outra janela.

```bash
"$HOME/Applications/Sikarugir/Steam Windows.app/Contents/MacOS/launcher" WSS-wineserverkill
```

**A primeira abertura demora**
O jogo está preparando os gráficos (shaders). As próximas são mais rápidas.

**Download lento**
Veja se a Steam do Mac não está baixando algo ao mesmo tempo.

## Segurança

- O Wine e o modelo de app têm versão fixa e só são usados se o SHA-256 conferir.
- O instalador da Steam vem do servidor da Valve por HTTPS, mas sem SHA-256 fixo, porque a Valve pode atualizá-lo.
- O script não usa `sudo` e não desliga proteções do macOS.
- O app montado só pode ser lido pelo seu usuário do Mac.
- Wine e Sikarugir não são autenticados pela Apple. Usar este projeto é confiar neles.

## Desinstalar

Apague o app em `~/Applications/Sikarugir`. **Os jogos instalados ficam dentro dele e são apagados junto.**

## Não compartilhe o app montado

Depois do login, ele guarda a sessão da sua Steam: quem receber uma cópia pode ter acesso à sua conta. Compartilhe só este repositório.

## Licença

O script é [MIT](LICENSE). O que ele baixa tem licença própria: Wine e Sikarugir, Steam (Valve) e D3DMetal (Apple, que [não permite uso comercial](https://github.com/Sikarugir-App/Sikarugir#readme)). Nada disso é distribuído aqui.
