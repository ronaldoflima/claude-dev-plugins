---
name: windows-abnt2-keys
description: Configura e diagnostica teclado ANSI US (incluindo Logitech MX Keys S) no Windows usando ABNT2 nativo e uma camada opcional AutoHotkey v2. Use para cedilha, til, acentos, barra, interrogação, barra invertida e pipe no Windows. Não aplica remapeamentos do macOS.
---

# ABNT2 no Windows com teclado ANSI

## Entrada e comandos

- `/windows-abnt2-keys:windows-abnt2-keys`: diagnosticar, comparar a opção nativa e orientar teste isolado.
- `/windows-abnt2-keys:windows-abnt2-keys status`: somente leitura; executar `scripts/diagnose.ps1`.
- `/windows-abnt2-keys:windows-abnt2-keys test`: executar diagnóstico `-Probe`; apresentar o roteiro em `references/validation.md`. Só abrir teste interativo quando o usuário estiver livre para fazê-lo.
- `/windows-abnt2-keys:windows-abnt2-keys stop`: encerrar apenas a instância deste script via sua bandeja/janela; não matar outras instâncias AutoHotkey.

Resolva os caminhos relativamente a este SKILL.md, nunca presuma `~/.claude/skills`. Execute PowerShell normalmente; não altere ExecutionPolicy nem use Bypass. Caso política corporativa impeça, relate o bloqueio.

## Workflow

1. Leia `references/validation.md`. Verifique Windows, linguagens cadastradas, layout da janela de teste e ferramentas existentes. O idioma cadastrado não prova o layout ativo. `diagnose.ps1 -Probe` lê os layouts carregados e consulta ToUnicodeEx sem ativar layout nem enviar entrada.
2. Preserve o estado: registre visualmente o layout da janela antes do teste. Não mude linguagem padrão, registro, Scancode Map, atalhos do sistema ou configurações do Logitech. Se ABNT2 não estiver cadastrado, explique a adição manual nas opções de idioma antes de qualquer mudança autorizada.
3. Prefira ABNT2 nativo (`00010416`): AltGr+Q para `/`, AltGr+W para `?`; cedilha e acentos vêm do layout. No ANSI falta a tecla ISO SC056 para `\` e `|`. Não migre para US International automaticamente: mudaria posições de cedilha e teclas mortas.
4. Se a lacuna ou preferência justificar, use `assets/mx-keys.ahk` com AutoHotkey **v2** existente, ou ZIP portátil da distribuição oficial. Para instalar, use `scripts/setup.ps1 -Archive <ZIP>` com o ZIP oficial 2.0.34. Adicione `-Startup` somente quando solicitado. O roteiro em `references/validation.md` inclui instalação, verificação e remoção do início automático. Não requer admin. Não contornar SmartScreen ou política de execução. Fonte: https://github.com/AutoHotkey/AutoHotkey/releases.
5. Execute primeiro `AutoHotkey64.exe /ErrorStdOut "<skill>/assets/mx-keys.ahk" --check`. O modo sem argumentos só mostra ajuda e sai; não há ativação implícita. Para teste manual: `--test AltGr`. Alternativas de prefixo: CapsLock ou F13 a F24, estes últimos apenas se o teclado já produzir essa tecla. Não configure essas teclas no Logitech automaticamente.
6. Use AltGr (Alt direito) no MX Keys US com ABNT2. Q e W continuam nativos. Com AltGr, somente Z e a posição US / com e sem Shift são remapeados. CapsLock e F13 a F24 continuam disponíveis como alternativas. Win+Backspace envia Ctrl+Backspace no perfil AltGr. O atalho usa qualquer tecla Win, sem Shift, Alt ou Ctrl. Alt esquerdo fica livre.
7. Escolha um modo por vez. Use `--test AltGr` na janela isolada, `--notepad AltGr` no Bloco de Notas ou `--global AltGr` quando o usuário quiser todos os aplicativos, inclusive jogos. O modo global exige AltGr e ABNT2 na janela ativa. Vale para todos os teclados. No ícone MX Keys - AltGr global (ABNT2), use Suspend Hotkeys para suspender ou Exit para encerrar.
8. Faça o aceite manual, feche a janela de teste/saia pelo ícone da instância e restaure o layout anterior na janela testada. Não salve texto digitado. Se o usuário estiver usando o computador, limite-se ao diagnóstico e ao `--check`; entregue o teste preciso sem alegar validação física.

## Regras opcionais

As posições são scan codes do teclado PC, não os nomes produzidos pelo layout:

| Prefixo escolhido + posição US | Resultado |
|---|---|
| Q (SC010) | `/` |
| W (SC011) | `?` |
| Z (SC02C) | `\` |
| Shift+Z | `|` |
| / (SC035) | `/` |
| Shift+/ | `?` |

O modo AltGr aceita o Ctrl esquerdo que o Windows pode gerar junto com Alt direito. Ctrl esquerdo físico + Alt direito também pode acionar estas quatro combinações. Ctrl+C/V, Alt+Tab e demais atalhos Win permanecem nativos. Ç, ç, til e composição não são interceptados. A saída de símbolos usa SendText (Unicode), não emulação de tecla ABNT extra: aplicativos que não aceitam Unicode precisam de teste próprio. Nenhum histórico de teclas, texto ou clipboard é gravado/transmitido. Jogos com entrada direta e programas elevados podem ignorar os símbolos.

## Evidência do Mac e limites

A referência observada foi `com.apple.keylayout.Brazilian-ABNT2`, não ABC. As regras globais eram right_command+q → international1, +w → Shift+international1, +z → non_us_backslash, +slash → international1. Um perfil Logitech também fazia right_command → right_option e troca de left_command/left_option. A ordem/posição física efetiva não foi confirmada. Isto sustenta a intenção dos símbolos, não o transplante de modificadores. Não alterar o plugin macOS ou o Mac para configurar Windows.

Leia os resultados e pendências reais em `references/validation.md`. Nunca marque composição, atalhos ou teclado físico como aprovados só porque `--check` passou.
