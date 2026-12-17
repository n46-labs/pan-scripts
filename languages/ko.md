# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · 한국어 · [Español](es.md) · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

명령 하나로 Pan Studio에 필요한 환경을 준비합니다. Pan CLI, Pan Test와 필요한 모든 것을 설치합니다.

## 설치

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- 없는 것만 설치합니다: Node.js 24, Git, Python, Pan CLI, Pan Test, Playwright용 Chromium, Python 패키지, AI 도구용 PAN 스킬. 이미 있는 것은 건너뜁니다.
- 같은 명령을 다시 실행하면 Pan CLI와 Pan Test가 업데이트됩니다.
- 관리자 권한이 필요 없습니다. Linux에서는 시스템 패키지가 없을 때만 암호를 묻습니다.
- 설치가 끝나면 새 터미널을 열고 `pan --version`을 실행하세요.

변경 없이 확인만 하려면:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
