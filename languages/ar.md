# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · العربية

<p dir="rtl">أمر واحد يجهّز الحاسوب لاستخدام Pan Studio: ‏Pan CLI و Pan Test وكل ما يحتاجانه.</p>

## التثبيت

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

<ul dir="rtl"><li>يثبّت السكربت ما ينقص فقط: Node.js 24 و Git و Python و Pan CLI و Pan Test و Chromium من أجل Playwright وحزم Python ومهارات PAN لأدوات الذكاء الاصطناعي. ويتخطى ما هو موجود.</li><li>شغّل الأمر نفسه مرة أخرى لتحديث Pan CLI و Pan Test.</li><li>لا حاجة إلى صلاحيات المسؤول. على Linux يطلب السكربت كلمة المرور فقط عند نقص حزمة من النظام.</li><li>بعد الانتهاء، افتح نافذة طرفية جديدة وشغّل <code>pan --version</code>.</li></ul>

للفحص فقط دون أي تغيير:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
