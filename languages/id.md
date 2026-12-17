# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · Bahasa Indonesia · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Satu perintah menyiapkan komputer untuk Pan Studio: Pan CLI, Pan Test, dan semua yang dibutuhkan.

## Pemasangan

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Skrip hanya memasang yang belum ada: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium untuk Playwright, paket Python, dan skill PAN untuk alat AI. Yang sudah ada dilewati.
- Jalankan perintah yang sama lagi untuk memperbarui Pan CLI dan Pan Test.
- Tidak perlu hak administrator. Di Linux, skrip meminta kata sandi hanya jika ada paket sistem yang kurang.
- Setelah selesai, buka terminal baru lalu jalankan `pan --version`.

Hanya memeriksa, tanpa mengubah apa pun:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
