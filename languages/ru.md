# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · Русский · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Одна команда готовит компьютер к работе с Pan Studio: Pan CLI, Pan Test и всё, что им нужно.

## Установка

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Скрипт ставит только то, чего не хватает: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium для Playwright, пакеты Python и навыки PAN для ИИ-инструментов. Что уже есть, пропускается.
- Чтобы обновить Pan CLI и Pan Test, запустите ту же команду ещё раз.
- Права администратора не нужны. В Linux скрипт спросит пароль, только если не хватает системного пакета.
- После установки откройте новый терминал и выполните `pan --version`.

Только проверить, ничего не меняя:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
