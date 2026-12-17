# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · Deutsch · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Ein Befehl richtet den Computer für Pan Studio ein: Pan CLI, Pan Test und alles, was sie brauchen.

## Installation

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Das Skript installiert nur, was fehlt: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium für Playwright, Python-Pakete und die PAN-Skills für KI-Werkzeuge. Vorhandenes wird übersprungen.
- Führe denselben Befehl erneut aus, um Pan CLI und Pan Test zu aktualisieren.
- Administratorrechte sind nicht nötig. Unter Linux fragt das Skript nur nach dem Passwort, wenn ein Systempaket fehlt.
- Öffne danach ein neues Terminal und führe `pan --version` aus.

Nur prüfen, nichts ändern:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
