# Pan Stack starter kits

Sample content for a new project, generated with the same generator as **Create a project** on Pan Studio web.
Pan Studio Desktop downloads these files when you create a project (BA, Pan Design, Test, SA, Handover) and links the
projects together. Only YAML and Markdown — no source code.

| File | Content |
|---|---|
| `vi-auth.tgz` · `en-auth.tgz` | Sign-in + basic permissions: sign in, sign up, forgot password, profile, users, roles, a sample screen |
| `vi-blank.tgz` · `en-blank.tgz` | An empty skeleton |
| `manifest.json` | Kit list with `sha256` (Desktop checks it before use) and the placeholder name the kits are written with |
| `starter-kit.mjs` · `create.mjs` | The rename / link logic Desktop uses, plus a command line for use without Desktop |

Each kit holds `design-backoffice/` (Pan Design), `ba/` (Pan BA), `test/` (Pan Test) and `sa/` (Pan SA), written for the
system name «Pan Starter Kit» (code `PSK`). `create.mjs` renames them to your system name and folders:

```bash
node create.mjs --name "Acme News" --lang en --into ./acme                 # design, ba, test, sa
node create.mjs --name "Cổng tin tức" --lang vi --template blank --into ./cong-tin-tuc --parts ba,design
node create.mjs --name "Acme News" --into ./acme --dir ba=docs-ba             # folder name per part
```

Needs Node.js 18+ and `tar`. The kits are rebuilt from the Pan Stack design system (`pnpm build:starter-kits`).
