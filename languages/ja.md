# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · 日本語 · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

コマンド一つで Pan Studio の環境が整います。Pan CLI、Pan Test と、必要なものをすべて入れます。

## インストール

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- 足りないものだけを入れます: Node.js 24、Git、Python、Pan CLI、Pan Test、Playwright 用の Chromium、Python パッケージ、AI ツール用の PAN スキル。すでにあるものは飛ばします。
- 同じコマンドをもう一度実行すると、Pan CLI と Pan Test が更新されます。
- 管理者権限は不要です。Linux では、システムパッケージが足りないときだけパスワードを尋ねます。
- 終わったら新しいターミナルを開き、`pan --version` を実行します。

確認だけして何も変更しない場合:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
