# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · ไทย · [हिन्दी](hi.md) · [العربية](ar.md)

คำสั่งเดียวเตรียมเครื่องให้พร้อมใช้ Pan Studio: Pan CLI, Pan Test และทุกอย่างที่ต้องใช้

## การติดตั้ง

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- สคริปต์ติดตั้งเฉพาะสิ่งที่ยังไม่มี: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium สำหรับ Playwright, แพ็กเกจ Python และสกิล PAN สำหรับเครื่องมือ AI สิ่งที่มีอยู่แล้วจะข้ามไป
- รันคำสั่งเดิมอีกครั้งเพื่ออัปเดต Pan CLI และ Pan Test
- ไม่ต้องใช้สิทธิ์ผู้ดูแลระบบ บน Linux สคริปต์จะถามรหัสผ่านเฉพาะเมื่อขาดแพ็กเกจของระบบ
- เมื่อเสร็จแล้ว เปิดเทอร์มินัลใหม่แล้วรัน `pan --version`

ตรวจสอบอย่างเดียว ไม่เปลี่ยนแปลงอะไร:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
