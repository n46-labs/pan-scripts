# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · हिन्दी · [العربية](ar.md)

एक ही कमांड कंप्यूटर को Pan Studio के लिए तैयार करती है: Pan CLI, Pan Test और उनकी ज़रूरत की हर चीज़।

## इंस्टॉल करना

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- स्क्रिप्ट सिर्फ़ वही इंस्टॉल करती है जो नहीं है: Node.js 24, Git, Python, Pan CLI, Pan Test, Playwright के लिए Chromium, Python पैकेज और AI टूल के लिए PAN स्किल। जो पहले से है उसे छोड़ देती है।
- Pan CLI और Pan Test अपडेट करने के लिए वही कमांड फिर चलाएँ।
- एडमिनिस्ट्रेटर अधिकार की ज़रूरत नहीं है। Linux पर पासवर्ड तभी पूछा जाता है जब कोई सिस्टम पैकेज न हो।
- पूरा होने पर नया टर्मिनल खोलें और `pan --version` चलाएँ।

बिना कुछ बदले सिर्फ़ जाँचने के लिए:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
