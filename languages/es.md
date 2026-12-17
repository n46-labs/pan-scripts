# Pan scripts

[English](../README.md) · [Tiếng Việt](vi.md) · [简体中文](zh-CN.md) · [日本語](ja.md) · [한국어](ko.md) · Español · [Português (Brasil)](pt-BR.md) · [Français](fr.md) · [Deutsch](de.md) · [Italiano](it.md) · [Русский](ru.md) · [Türkçe](tr.md) · [Bahasa Indonesia](id.md) · [ไทย](th.md) · [हिन्दी](hi.md) · [العربية](ar.md)

Un solo comando prepara el equipo para Pan Studio: Pan CLI, Pan Test y todo lo que necesitan.

## Instalación

```powershell
# Windows (PowerShell)
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

```bash
# macOS, Linux
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

- El script instala solo lo que falta: Node.js 24, Git, Python, Pan CLI, Pan Test, Chromium para Playwright, los paquetes de Python y las skills de PAN para herramientas de IA. Lo que ya está se omite.
- Ejecuta el mismo comando otra vez para actualizar Pan CLI y Pan Test.
- No hacen falta permisos de administrador. En Linux, el script pide la contraseña solo si falta un paquete del sistema.
- Al terminar, abre una terminal nueva y ejecuta `pan --version`.

Solo comprobar, sin cambiar nada:

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```
