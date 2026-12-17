# Validação e operação segura

## Comparação

| Opção | Vantagem | Limite / decisão |
|---|---|---|
| ABNT2 nativo | Preserva posições de ç, til e acentos; AltGr+Q/W já produzem / e ? | ANSI não tem SC056 (\ e pipe). Preferido como base. |
| AutoHotkey v2 portátil | Camada pequena, reversível, prefixo explícito e janela restrita | Não distingue dispositivo; saída Unicode exige aceite por aplicativo. Opcional. |
| PowerToys Keyboard Manager | Ferramenta oficial alternativa para remapeamentos | Não foi instalado/testado; remapeamento de teclas/atalhos não resolve sozinho a falta física da tecla ISO e composição. Não é necessário neste projeto. |
| Layout personalizado/driver | Poderia definir outras posições | Exige instalação e altera a experiência de digitação. Não escolhido. |

## Instalação reproduzível

Use Windows x64, PowerShell 7 e o layout Português (Brasil ABNT2). Se necessário, adicione o teclado nas opções de idioma do Windows e selecione-o com Win+Espaço. Não é necessário instalar o Claude Code para usar os atalhos.

Na raiz de um clone do repositório, execute no PowerShell 7. O exemplo baixa o [ZIP oficial do AutoHotkey v2.0.34](https://github.com/AutoHotkey/AutoHotkey/releases/tag/v2.0.34) para um arquivo temporário exclusivo. Também é possível passar um ZIP já baixado a `-Archive`.

```powershell
$skill = '.\plugins\windows-abnt2-keys\skills\windows-abnt2-keys'
$setup = "$skill\scripts\setup.ps1"
$zip = Join-Path $env:TEMP ("AutoHotkey-" + [guid]::NewGuid() + ".zip")
Invoke-WebRequest 'https://github.com/AutoHotkey/AutoHotkey/releases/download/v2.0.34/AutoHotkey_2.0.34.zip' -OutFile $zip
& $setup -Archive $zip -Startup
$mx = & $setup -Action Status
$mx
```

O instalador confere o SHA-256 do release, extrai o interpretador de 64 bits, verifica as regras e copia os arquivos para `%LOCALAPPDATA%\claude-dev-plugins\windows-abnt2-keys`. O parâmetro `-Startup` cria o atalho **MX Keys ABNT2** na pasta de inicialização do usuário. O atalho funciona sem o checkout. Omitir esse parâmetro mantém o estado de inicialização existente. Para atualizar, repita a instalação e reinicie a instância pela bandeja e pelo atalho.

Para começar agora, escolha uma das linhas abaixo. Feche o modo anterior primeiro. No próximo login o atalho inicia o modo global automaticamente.

```powershell
& $mx.Executable $mx.Script --test AltGr
# ou
& $mx.Executable $mx.Script --notepad AltGr
# ou
& $mx.Executable $mx.Script --global AltGr
```

Para desativar o próximo início automático, execute `& $setup -Action RemoveStartup`. Encerre a instância atual por **Exit** na bandeja. Para desinstalar completamente, remova depois os dois arquivos indicados por `-Action Status`. A instalação não altera o layout padrão.

## Uso global com AltGr

Com ABNT2 na janela ativa, os atalhos valem para todos os teclados, sem exclusões por aplicativo. AltGr+Q/W continuam nativos. Jogos com entrada direta e janelas elevadas podem ignorar a saída Unicode. Clique com o botão direito em **MX Keys - AltGr global (ABNT2)** na bandeja e escolha **Suspend Hotkeys** ou **Exit**.

## Exclusão de palavra

No perfil AltGr com ABNT2, Win+Backspace envia Ctrl+Backspace ao aplicativo em foco. O aplicativo determina a separação das palavras. Teste em um campo descartável digitando "um dois" e pressione Win+Backspace no fim. Confira se "dois" foi apagado. Compare com Ctrl+Backspace no mesmo campo. A verificação automática registra o atalho sem executar a exclusão.

## Roteiro de teste físico

1. Não executar durante jogos ou digitação em outro aplicativo. Abrir a janela `--test AltGr`, anotar o layout anterior e selecionar **Português (Brasil ABNT2)** pelo seletor Windows para essa janela. Observar também se CapsLock está ligado e restaurar ao fim.
2. Sem prefixo, pressionar a posição US `;` (SC027): esperar `ç`; Shift+`;`: `Ç`. Posição US `'` (SC028) seguida de Espaço: `~`; seguida de A/O: `ã`/`õ`. Repetir com Shift+A/O: `Ã`/`Õ`. Posição US `[` seguida de E deve permitir acento agudo (`é`); confirmar também `á`, `â`, `ê` conforme o mapa ABNT2. Não substituir a composição por colagem de texto.
3. Pressionar o botão físico Alt direito/AltGr+Q e +W: esperar `/` e `?`. Registrar apenas aprovação/falha e a posição escolhida, não histórico de teclas. Se o botão não se comportar como AltGr, interromper e identificar o modo Windows do teclado antes de remapear.
4. Segure Alt direito. Teste a tecla US /, Shift com a mesma tecla, Z e Shift+Z. Espere, em ordem, barra, interrogação, barra invertida e pipe. Q e W continuam nativos. Para comparar, feche a janela e repita com --test CapsLock usando Caps Lock como prefixo.
5. Testar números e `@ # $ % & * ( ) - _ = + [ ] { }`, acentos, `; : < >`, letras com Shift e sem Shift. ABNT2 muda as legendas de várias posições US: por exemplo US `]` dá `[`/`{` e US `\` dá `]`/`}`. Conferir no mapa Microsoft.
6. Digitar texto descartável, selecionar e testar Ctrl+C/V/X/Z/A e Ctrl+Shift+setas. O teste de clipboard é manual. preservar previamente qualquer conteúdo importante do clipboard. Confirmar Alt+Tab e atalhos Win habituais sem redefini-los.
7. Sair para outra janela: a camada deve estar inativa. Trocar a janela de teste para o layout anterior: a camada deve ficar inativa fora do ABNT2. Não testar em jogos. Fechar o teste, restaurar layout/CapsLock anteriores e descartar o texto. Para `--notepad`, sair da instância pelo ícone AutoHotkey; fechar apenas o Notepad não encerra o script.

## Resultados dos testes

- No MX Keys S US com ABNT2, o teste manual confirmou os caracteres nativos, a camada CapsLock e os quatro símbolos do Alt direito na janela isolada. Win+Backspace foi confirmado no modo global.
- O diagnóstico em PowerShell 7 confirmou as sete traduções nativas, incluindo a posição ISO SC056, ausente no ANSI. Execute `& "$skill\scripts\diagnose.ps1" -Probe` para repetir sem trocar o layout.
- O instalador foi executado duas vezes. O atalho foi aberto manualmente e iniciou a cópia instalada em modo global. Login após reinicialização, jogos, modo Notepad e carregamento pelo Claude Code não foram verificados.

## Fontes primárias

- [Microsoft ABNT2, KLID 00010416](https://learn.microsoft.com/en-us/globalization/keyboards/kbdbr_2)
- [Microsoft ToUnicodeEx e flag sem mudança de estado](https://learn.microsoft.com/en-us/windows/win32/api/winuser/nf-winuser-tounicodeex)
- [AutoHotkey v2 Hotkeys / combinações e AltGr](https://www.autohotkey.com/docs/v2/Hotkeys.htm)
- [AutoHotkey v2 HotIf](https://www.autohotkey.com/docs/v2/lib/HotIf.htm)
- [AutoHotkey v2 SendText](https://www.autohotkey.com/docs/v2/lib/Send.htm#SendText)
- [Código da documentação oficial](https://github.com/AutoHotkey/AutoHotkeyDocs/tree/v2/docs)
- [Distribuição oficial portátil](https://github.com/AutoHotkey/AutoHotkey/releases/tag/v2.0.34)

- [Claude Code: estrutura de plugins e skills qualificadas](https://code.claude.com/docs/en/plugins/overview)
