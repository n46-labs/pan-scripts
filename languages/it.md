# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · Italiano · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Un solo comando prepara il computer per Pan Studio: Pan CLI, Pan Test e tutto ciò che serve.

## Installazione

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Lo script installa solo ciò che manca: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium per Playwright, i pacchetti Python e le skill PAN per gli strumenti di IA. Ciò che è già presente viene saltato.
- Esegui di nuovo lo stesso comando per aggiornare Pan CLI e Pan Test.
- Non servono permessi di amministratore. Su Linux lo script chiede la password solo se manca un pacchetto di sistema.
- Al termine, apri un nuovo terminale ed esegui `pan --version`.

Solo controllo, senza modifiche:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
