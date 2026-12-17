# claude-dev-plugins

Coleção pessoal de plugins/skills para [Claude Code](https://claude.com/claude-code).

## Instalação

```
/plugin marketplace add ronaldoflima/claude-dev-plugins
/plugin install mac-to-linux-keys@claude-dev-plugins
```

## Skills

- **mac-to-linux-keys** — migra atalhos de teclado do Ubuntu/Linux para macOS usando Karabiner-Elements, hidutil e ferramentas complementares.

## Windows (MX Keys S US / ANSI)

[Instalar no Windows com início automático e consultar a remoção](plugins/windows-abnt2-keys/skills/windows-abnt2-keys/references/validation.md#instalação-reproduzível). O procedimento usa PowerShell 7 e funciona sem Claude Code.

O plugin **windows-abnt2-keys** mantém ABNT2 e atalhos nativos do Windows, com diagnóstico somente leitura e regras opcionais AutoHotkey v2 para teste isolado, Notepad ou uso global com AltGr. Alt direito com / e Z, com ou sem Shift, produz barra, interrogação, barra invertida e pipe. Win+Backspace envia Ctrl+Backspace. Veja o [workflow](plugins/windows-abnt2-keys/skills/windows-abnt2-keys/SKILL.md) e o [aceite manual e limitações](plugins/windows-abnt2-keys/skills/windows-abnt2-keys/references/validation.md).

```text
/plugin install windows-abnt2-keys@claude-dev-plugins
/windows-abnt2-keys:windows-abnt2-keys status
```

Para desenvolvimento local, antes de publicar: `claude --plugin-dir ./plugins/windows-abnt2-keys`.
