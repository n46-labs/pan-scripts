# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · Türkçe · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Tek komut bilgisayarı Pan Studio için hazırlar: Pan CLI, Pan Test ve ihtiyaç duydukları her şey.

## Kurulum

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Betik yalnızca eksikleri kurar: Node.js 24, Git, Python, Pan CLI, Pan Test, Playwright için Chromium, Python paketleri ve yapay zekâ araçları için PAN becerileri. Zaten olanlar atlanır.
- Pan CLI ve Pan Test’i güncellemek için aynı komutu yeniden çalıştırın.
- Yönetici izni gerekmez. Linux’ta betik yalnızca bir sistem paketi eksikse parola sorar.
- Bitince yeni bir terminal açıp `pan --version` yazın.

Hiçbir şeyi değiştirmeden yalnızca denetlemek için:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
