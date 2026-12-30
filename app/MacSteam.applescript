-- Instala a Steam de Windows na primeira vez (com o instalar.sh) e, depois, só abre.
on run
	-- MACSTEAM_NOME existe só para os testes: usa outro nome e não pergunta nada.
	set nome to system attribute "MACSTEAM_NOME"
	set teste to nome is not ""
	if not teste then set nome to "Steam Windows"
	set alvo to (POSIX path of (path to home folder)) & "Applications/Sikarugir/" & nome & ".app"
	if funciona("test -f " & quoted form of (alvo & "/Contents/SharedSupport/prefix/drive_c/Program Files (x86)/Steam/steam.exe")) then
		abrir(alvo, teste)
		return
	end if

	if not teste then
		display dialog "Vou baixar e montar a Steam de Windows neste Mac. Leva alguns minutos e precisa de 10 GB livres, fora os jogos." & return & return & "Atenção: jogos online com anti-cheat podem não abrir ou punir a sua conta." buttons {"Cancelar", "Instalar"} default button "Instalar" cancel button "Cancelar" with title "MacSteam" with icon note
	end if
	instalarRosetta()

	set recursos to POSIX path of (path to me) & "Contents/Resources/"
	set registro to (do shell script "mktemp -d") & "/MacSteam.log"
	set pid to do shell script "/bin/bash " & quoted form of (recursos & "instalar.sh") & " " & quoted form of nome & " > " & quoted form of registro & " 2>&1 < /dev/null & echo $!"
	set progress total steps to 6
	set progress completed steps to 0
	set progress description to "Preparando..."
	set progress additional description to "Pode continuar usando o Mac. Não abra outro programa de Windows agora."
	try
		repeat while funciona("kill -0 " & pid)
			set passos to do shell script "grep '^==> ' " & quoted form of registro & " | cut -c5- || true"
			if passos is not "" then
				set progress completed steps to (count paragraphs of passos) - 1
				set progress description to last paragraph of passos
			end if
			delay 1
		end repeat
	on error number -128
		-- O instalar.sh apaga o que criou quando é interrompido.
		set progress description to "Cancelando e apagando o que foi baixado..."
		do shell script "kill -TERM " & pid & "; pkill -TERM -P " & pid & "; for i in $(seq 60); do kill -0 " & pid & " 2>/dev/null || break; sleep 1; done; true"
		return
	end try

	if funciona("grep -q '^==> Pronto!' " & quoted form of registro) then
		set progress completed steps to 6
		do shell script "cp " & quoted form of (recursos & "applet.icns") & " " & quoted form of (alvo & "/Contents/Resources/Configure.icns") & " && touch " & quoted form of alvo
	else
		set motivo to do shell script "grep '^ERRO: ' " & quoted form of registro & " | tail -n 1 | cut -c7- || true"
		if motivo is "" then set motivo to "a instalação parou sem dizer o motivo."
		set resposta to display dialog "Não deu certo: " & motivo buttons {"Ver registro", "Fechar"} default button "Fechar" with title "MacSteam" with icon caution
		if button returned of resposta is "Ver registro" then do shell script "open -t " & quoted form of registro
	end if
end run

on abrir(alvo, teste)
	-- Atualizar o macOS pode remover o Rosetta, e sem ele nada abre nem avisa.
	instalarRosetta()
	if not funciona("arch -x86_64 /usr/bin/true") then
		display dialog "A Steam precisa do Rosetta, da Apple, e ele não foi instalado. Confira a internet e abra o MacSteam de novo." buttons {"Fechar"} default button "Fechar" with title "MacSteam" with icon caution
		return
	end if
	-- O Wine aparece como .../wine/lib/wine/../../bin/wineserver.
	set servidor to quoted form of (alvo & "/Contents/SharedSupport/wine/.*bin/wineserver")
	if not teste and funciona("pgrep -f " & servidor) then
		set resposta to display dialog "A Steam já está aberta. Se ela travou ou a janela sumiu, reinicie." & return & return & "Reiniciar fecha também o jogo aberto." buttons {"Reiniciar", "OK"} default button "OK" with title "MacSteam" with icon note
		if button returned of resposta is "OK" then return
		funciona(quoted form of (alvo & "/Contents/MacOS/launcher") & " WSS-wineserverkill; for i in $(seq 20); do pgrep -f " & servidor & " || break; sleep 1; done")
	end if
	if not teste and querAtualizar() then return
	do shell script "open " & quoted form of alvo
end abrir

-- Só avisa e abre o site: nada é trocado sem a pessoa baixar.
on querAtualizar()
	set ajuste to "io.github.macsteamapp.macsteam avisarDepoisDe"
	-- Quem escolhe "Depois" só vê o aviso de novo em 3 dias.
	if funciona("[ \"$(defaults read " & ajuste & ")\" -gt \"$(date +%s)\" ]") then return false
	try
		set versaoAtual to do shell script "defaults read " & quoted form of ((POSIX path of (path to me)) & "Contents/Info") & " CFBundleShortVersionString"
		set nova to do shell script quoted form of ((POSIX path of (path to me)) & "Contents/Resources/versao-nova.sh") & " " & quoted form of versaoAtual
	on error
		return false
	end try
	if nova is "" then return false
	set resposta to display dialog "Saiu o MacSteam " & nova & ". O seu é o " & versaoAtual & "." & return & return & "Baixe no site e arraste para Aplicativos, no lugar do atual. Seus jogos e seu login continuam." buttons {"Depois", "Abrir o site"} default button "Abrir o site" with title "MacSteam" with icon note
	if button returned of resposta is "Depois" then
		funciona("defaults write " & ajuste & " -int $(($(date +%s) + 259200))")
		return false
	end if
	do shell script "open https://macsteamapp.github.io"
	return true
end querAtualizar

on instalarRosetta()
	if not funciona("[ \"$(sysctl -n hw.optional.arm64)\" = 1 ]") then return -- Intel: o instalar.sh recusa e explica
	if funciona("arch -x86_64 /usr/bin/true") then return
	display dialog "Falta o Rosetta, da Apple, que roda programas de Intel neste Mac." & return & return & "Ao continuar, você aceita a licença da Apple para ele: apple.com/legal/sla" buttons {"Cancelar", "Aceitar e instalar"} default button "Aceitar e instalar" cancel button "Cancelar" with title "MacSteam" with icon note
	funciona("softwareupdate --install-rosetta --agree-to-license")
end instalarRosetta

on funciona(comando)
	try
		with timeout of 1800 seconds
			do shell script comando
		end timeout
		return true
	on error number n
		if n is -128 then error number -128
		return false
	end try
end funciona
