# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · Français · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Une seule commande prépare l’ordinateur pour Pan Studio : Pan CLI, Pan Test et tout ce dont ils ont besoin.

## Installation

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Le script installe seulement ce qui manque : Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium pour Playwright, les paquets Python et les skills PAN pour les outils d’IA. Ce qui est déjà présent est ignoré.
- Relancez la même commande pour mettre à jour Pan CLI et Pan Test.
- Aucun droit d’administrateur n’est nécessaire. Sous Linux, le script demande le mot de passe seulement s’il manque un paquet système.
- Ensuite, ouvrez un nouveau terminal et lancez `pan --version`.

Vérifier sans rien modifier :

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
