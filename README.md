<img src="app/icone.svg" alt="" width="128">

# MacSteam

[![Teste](https://github.com/macsteamapp/MacSteam/actions/workflows/teste.yml/badge.svg?branch=main)](https://github.com/macsteamapp/MacSteam/actions/workflows/teste.yml)

**A Steam de Windows no seu Mac, para tentar rodar jogos que não têm versão para Mac.** Grátis, sem máquina virtual e sem limite de tempo. Conheça o [site do MacSteam](https://macsteamapp.github.io/).

## Instalar

### [⬇️ Baixar o MacSteam.dmg](https://github.com/macsteamapp/MacSteam/releases/latest/download/MacSteam.dmg)

1. Abra o arquivo baixado e arraste o **MacSteam** para **Applications** (Aplicativos).
2. Abra o MacSteam. Na primeira vez **o Mac vai bloquear**, porque o app não é registrado na Apple (o registro é pago). Feche o aviso, vá em **Ajustes do Sistema → Privacidade e Segurança**, role até o fim e clique em **Abrir Mesmo Assim**.
3. Clique em **Instalar** e espere alguns minutos. Quando a Steam abrir, entre na sua conta e instale os jogos.

Depois disso, é só abrir o **MacSteam** para entrar na Steam.

<details>
<summary><b>Prefere o Terminal?</b> Uma linha, sem o bloqueio do Mac</summary>

```bash
/bin/bash -c "$(curl -fsSL https://github.com/macsteamapp/MacSteam/releases/latest/download/instalar.sh)"
```

Para abrir depois, procure por **Steam Windows** no Spotlight.

</details>

A Steam e os jogos ficam em `~/Applications/Sikarugir/Steam Windows.app`.

> [!WARNING]
> **Jogos online podem dar ban.** Leia [Antes de usar](#antes-de-usar). O app e o comando rodam o mesmo script: se quiser, [leia o código](instalar.sh) antes.

## Funciona no meu Mac?

| Mac | macOS | Situação |
|---|---|---|
| Apple Silicon (M1 ou mais novo) | 15, 26 e 27 | **Recomendado.** DirectX 11 e 12 |
| Apple Silicon (M1 ou mais novo) | 14.6 ou mais novo | Deve funcionar, mas ninguém testou |
| Intel | qualquer um | Não funciona: testamos, e a Steam não instala |
| Máquina virtual | qualquer um | Não funciona |

Você também precisa de 10 GB livres, fora os jogos, e de fechar outros programas de Windows (Wine, CrossOver) durante a instalação. Se faltar o Rosetta, o script instala, e a Apple pede para você aceitar a licença.

<details>
<summary>O que foi testado de verdade</summary>

- **Jogo rodando:** só no M5 Max com macOS 27.
- **Instalação até a Steam abrir:** M5 Max com macOS 27 e, a cada mudança no script, Macs virtuais do GitHub com macOS 15 e 26. Esses virtuais não testam jogos nem o D3DMetal.

</details>

## Jogos testados

| Jogo | Mac | Resultado |
|---|---|---|
| Marvel Rivals | M5 Max, macOS 27.2 | Abre, entra na conta e joga online (dezembro de 2026) |

**[Testou outro jogo? Conte aqui](https://github.com/macsteamapp/MacSteam/issues/new?title=Jogo%3A%20&body=Jogo%3A%20%0AModelo%20do%20Mac%3A%20%0AVers%C3%A3o%20do%20macOS%3A%20%0AO%20que%20aconteceu%3A%20)**, funcionando ou não.

**Nem adianta baixar:** Valorant, Fortnite, Call of Duty, Apex Legends, Destiny 2, Rainbow Six Siege, PUBG e o modo online do GTA V. O anti-cheat deles [não aceita esse tipo de programa no Mac](https://macgamefps.com/windows-games-on-mac), e isso não tem conserto por aqui.

**O jogo tem versão para Mac?** Use a Steam de Mac: roda melhor.

## Antes de usar

- **Risco de ban.** Jogos online com anti-cheat podem não abrir ou punir a conta. No começo de 2025, a NetEase baniu por engano jogadores de Marvel Rivals no Mac e no Linux, e [depois reverteu](https://appleinsider.com/articles/25/01/04/netease-reverses-bans-on-macos-linux-players-of-marvel-rivals). Este projeto não burla anti-cheat, e pedidos para isso não serão aceitos.
- **Nem todo jogo funciona.** Veja a lista de testados acima.
- **Não é isolado.** Os programas de Windows conseguem ler o disco do Mac pela unidade `Z:`. Instale só o que você confia.
- **Tem prazo.** Depende do Rosetta, que a Apple [mantém completo só até o macOS 27](https://appleinsider.com/articles/25/06/10/macos-27-will-be-the-last-operating-system-to-fully-support-rosetta-2). No macOS 28 pode parar de funcionar.
- **Não é oficial.** O ícone é um desenho próprio. Sem vínculo com Valve, Apple, NetEase ou Sikarugir.
- **Não compartilhe o app montado.** Depois do login, ele guarda a sessão da sua Steam: quem receber uma cópia pode ter acesso à sua conta. Compartilhe só este repositório.

## Problemas comuns

**A Steam travou, sumiu ou não abre**
Abra o MacSteam de novo e clique em **Reiniciar**.

**Erro 0x3008 ou "Unexpected Transport Error"**
Desligue a VPN, inclusive as que ficam em segundo plano, e reinicie a Steam pelo MacSteam. [Foi o que resolveu](https://github.com/Sikarugir-App/Sikarugir/issues/332) para outras pessoas.

**A Steam diz que está sem conexão logo depois do login**
Sua conta pode ter aberto em outro lugar, como a Steam de Mac. Feche a outra e reinicie.

**O jogo está lento ou engasgando**
- Nos primeiros minutos é normal: o Mac está preparando os gráficos.
- Baixe a resolução e deixe os gráficos no baixo. Se o jogo oferecer **DLSS**, ligue: no Mac ele usa o MetalFX, da Apple.
- Limite o jogo a 30 ou 60 quadros. Isso ajuda muito no MacBook Air, que não tem ventoinha e perde velocidade quando esquenta.
- Com 8 GB de memória, feche o navegador e os outros apps. Jogos pesados podem fechar sozinhos.
- Se piorar com o tempo, feche e abra o jogo.

**Atualizei o macOS e parou de abrir**
A atualização pode remover o Rosetta. Abra o MacSteam, que ele instala de novo.

**"O Steam precisa estar on-line para atualizar"**
A Steam desiste de arquivos grandes quando a conexão está lenta. O script tenta completar os arquivos sozinho. Se ainda falhar, desligue a VPN e rode de novo.

**O jogo trava em "conectando-se" no primeiro login**
Aconteceu com Marvel Rivals. Abra o MacSteam, clique em **Reiniciar** e, na tela de login do jogo, espere um ou dois minutos em outra janela.

**A primeira abertura demora**
O jogo está preparando os gráficos (shaders). As próximas são mais rápidas.

**Download lento**
Veja se a Steam do Mac não está baixando algo ao mesmo tempo.

## Segurança

- O Wine e o modelo de app têm versão fixa e só são usados se o SHA-256 conferir.
- O instalador da Steam vem do servidor da Valve por HTTPS, mas sem SHA-256 fixo, porque a Valve pode atualizá-lo.
- O script não usa `sudo` e não desliga proteções do macOS.
- O app montado só pode ser lido pelo seu usuário do Mac.
- O `MacSteam.dmg` é montado pelo GitHub a partir deste código ([app/montar.sh](app/montar.sh)). Ele não traz Wine, Steam nem D3DMetal: tudo é baixado na hora da instalação.
- Ao abrir a Steam, o MacSteam pergunta ao GitHub qual é a versão mais nova. Se houver uma, ele avisa e abre o site, mas não troca nada sozinho.
- O MacSteam, o Wine e o Sikarugir não são autenticados pela Apple. Usar este projeto é confiar neles.

## Outras opções

<details>
<summary>Baixar o projeto ou usar outro nome</summary>

```bash
git clone https://github.com/macsteamapp/MacSteam.git
cd MacSteam
./instalar.sh "Meus Jogos"
```

</details>

**Desinstalar:** apague o MacSteam e o app em `~/Applications/Sikarugir`. **Os jogos ficam dentro dele e são apagados junto.**

## Apoie o projeto

O MacSteam é grátis e vai continuar assim. Se ele te ajudou, você pode [doar pelo LivePix](https://livepix.gg/doomguy), por Pix ou cartão, na página **doomguy**. A doação não libera nada a mais no app.

## Créditos e licença

Quem faz a parte difícil é o [Sikarugir](https://github.com/Sikarugir-App/Sikarugir), com Wine e o D3DMetal da Apple. O script é [MIT](LICENSE). O que ele baixa tem licença própria: Wine e Sikarugir, Steam (Valve) e D3DMetal (Apple, que [não permite uso comercial](https://github.com/Sikarugir-App/Sikarugir#readme)). Nada disso é distribuído aqui.
