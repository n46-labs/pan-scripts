# Pan scripts

[English](../README.md) · Tiếng Việt · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Một lệnh chuẩn bị máy cho Pan Studio: Pan CLI, Pan Test và mọi thứ chúng cần.

## Cài đặt

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- Script cài những phần còn thiếu: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium cho Playwright, gói Python và skill PAN cho công cụ AI. Phần đã có thì bỏ qua.
- Chạy lại đúng lệnh đó để cập nhật Pan CLI và Pan Test.
- Không cần quyền quản trị. Trên Linux, script chỉ hỏi mật khẩu khi thiếu gói hệ thống.
- Cài xong, mở cửa sổ terminal mới rồi gõ `pan --version`.

Chỉ kiểm tra, không thay đổi gì:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
