# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · Português (Brasil) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Um único comando prepara o computador para o Pan Studio: Pan CLI, Pan Test e tudo de que eles precisam.

## Instalação

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- O script instala só o que falta: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium para o Playwright, pacotes Python e as skills PAN para ferramentas de IA. O que já existe é ignorado.
- Execute o mesmo comando de novo para atualizar o Pan CLI e o Pan Test.
- Não precisa de permissão de administrador. No Linux, o script pede a senha só quando falta um pacote do sistema.
- Ao terminar, abra um novo terminal e execute `pan --version`.

Só verificar, sem mudar nada:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
