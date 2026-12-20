# Pan scripts

One command sets up a computer for Pan Studio: [Pan CLI](https://www.npmjs.com/package/@pan-stack/cli), [Pan Test](https://www.npmjs.com/package/@pan-stack/test) and everything they need. Run it again to update.

English · [Tiếng Việt](languages/vi.md) · [简体中文](languages/zh-CN.md) · [日本語](languages/ja.md) · [한국어](languages/ko.md) · [Español](languages/es.md) · [Português (Brasil)](languages/pt-BR.md) · [Français](languages/fr.md) · [Deutsch](languages/de.md) · [Italiano](languages/it.md) · [Русский](languages/ru.md) · [Türkçe](languages/tr.md) · [Bahasa Indonesia](languages/id.md) · [ไทย](languages/th.md) · [हिन्दी](languages/hi.md) · [العربية](languages/ar.md)

## Install

**Windows** (PowerShell)

```powershell
irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1 | iex
```

**macOS and Linux**

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash
```

When it finishes, open a new terminal and run `pan --version`.

## What it does

The script installs what is missing and skips what you already have.

| Item | Where it comes from |
|---|---|
| Node.js 24 | With nvm: `nvm install 24`, set as the default unless the default is already newer. Without nvm: nodejs.org, checked against its published checksum, in `~/.pan/node` |
| Git | git-scm.com on Windows, Homebrew or Apple developer tools on macOS, your package manager on Linux |
| Python 3.9 or later | python.org on Windows, the same sources as Git elsewhere |
| Pan CLI and Pan Test | npm, always the latest version |
| Chromium | Playwright, the version Pan Test uses |
| `playwright` and `pyyaml` for Python | PyPI, for your account only |
| PAN skills | added to the AI tools found on the computer |

- It needs no administrator rights on Windows and macOS. On Linux it asks for your password only to add a missing system package.
- If no AI tool is installed, it offers Claude Code, Codex or Grok and runs the vendor's own installer.
- If your Node.js is older than 24, it stays installed. New terminals use Node.js 24 first.

## Update

Run the install command again. If everything is current, it takes a few seconds.

## Options

| macOS, Linux | Windows | Effect |
|---|---|---|
| `--check` | `-Check` | Show what is installed and what is missing. Changes nothing. |
| `--ai claude,codex,grok` | `-Ai claude,codex,grok` | Also install these AI tools. `none` skips the question. |
| `--no-python` | `-NoPython` | Skip Python and its packages. |
| `--no-browser` | `-NoBrowser` | Skip Chromium. |
| `--no-skills` | `-NoSkills` | Skip the PAN skills. |

```bash
curl -fsSL https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.sh | bash -s -- --check
```

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/n46-labs/pan-scripts/main/install.ps1))) -Check
```

## If something goes wrong

- **`pan` is not found:** open a new terminal. The current one still has the old PATH.
- **macOS shows a window about developer tools:** confirm it, wait until it finishes, then run the command again. Git and Python come with them.
- **Windows says a file is in use:** close Pan Studio and other terminals, then run the command again.
- **Your company uses a proxy:** set `HTTPS_PROXY` before you run the command.

## Uninstall

```bash
npm uninstall -g @pan-stack/cli @pan-stack/test
```

Then delete `~/.pan/node` and the two lines marked `# Pan` in your shell start-up file. On Windows, delete `%USERPROFILE%\.pan\node` and remove it from your user PATH.

## Starter kits

[`starter-kits/`](starter-kits/README.md) holds the sample content (YAML / Markdown) Pan Studio Desktop uses for
**Create a project**: design, BA documents, tests and architecture, linked together, in Vietnamese and English.

## License

NaNa Software. See LICENSE.txt.
