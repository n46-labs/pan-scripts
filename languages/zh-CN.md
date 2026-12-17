# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · 简体中文 · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

一条命令为 Pan Studio 准备好电脑：Pan CLI、Pan Test 以及它们需要的一切。

## 安装

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- 脚本只安装缺少的部分：Node.js 24、Git、Python、Pan CLI、Pan Test、Playwright 用的 Chromium、Python 包，以及给 AI 工具用的 PAN 技能。已有的会跳过。
- 再次运行同一条命令即可更新 Pan CLI 和 Pan Test。
- 不需要管理员权限。在 Linux 上，只有缺少系统软件包时才会询问密码。
- 安装完成后，打开新的终端窗口并运行 `pan --version`。

只检查，不做任何更改：

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
