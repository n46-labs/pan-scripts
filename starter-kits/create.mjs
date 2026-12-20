#!/usr/bin/env node
// Pan Stack starter kits — create linked design + BA + test + architecture projects from the shared samples
// (the same content Pan Studio Desktop uses for «Create a project»). Needs Node.js 18+ and `tar`.
//
//   node create.mjs --name "Acme News" --lang en --into ./acme
//   node create.mjs --name "Cổng tin tức" --lang vi --template blank --into ./cong-tin-tuc --parts ba,design,test
//   node create.mjs ... --dir ba=docs-ba --dir design=web-design      # folder name per part (default: part name)
//
// Options: --template auth|blank (default auth: sign-in, sign-up, forgot password, users, roles) · --parts (default
// design,ba,test,sa) · --kits <url> (default the public pan-scripts repo). A handover document can be added afterwards
// with `pan handover doc init <folder> --title "…"` (@pan-stack/cli), then `ba: ../<ba folder>` in .panhandover.yaml.
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'

import { applyKit, checkTargets, extractKit, KIT_BASE_URL, KIT_PARTS, linkToBa, loadKit } from './starter-kit.mjs'

const argv = process.argv.slice(2)
const opt = (name, fallback) => {
  const i = argv.indexOf(`--${name}`)
  return i >= 0 && argv[i + 1] ? argv[i + 1] : fallback
}
const dirsArg = argv.flatMap((a, i) => (a === '--dir' && argv[i + 1] ? [argv[i + 1]] : []))

const name = opt('name')
const into = opt('into')
if (!name || !into) {
  console.error('Usage: node create.mjs --name "<system name>" --into <parent folder> [--lang vi|en] [--template auth|blank] [--parts design,ba,test,sa] [--dir part=folder]')
  process.exit(2)
}
const lang = opt('lang', 'en') === 'vi' ? 'vi' : 'en'
const template = opt('template', 'auth') === 'blank' ? 'blank' : 'auth'
const parts = opt('parts', KIT_PARTS.join(',')).split(',').map(s => s.trim()).filter(p => KIT_PARTS.includes(p))
const dirs = Object.fromEntries(parts.map(p => [p, p]))
for (const d of dirsArg) {
  const [k, v] = d.split('=')
  if (parts.includes(k) && v) dirs[k] = v
}

const parent = path.resolve(into)
fs.mkdirSync(parent, { recursive: true })
const checks = checkTargets(parent, parts.map(kind => ({ kind, dir: dirs[kind] })))
const bad = checks.filter(c => c.status !== 'ok' && c.status !== 'reuse')
if (bad.length) {
  for (const c of bad) console.error(`✗ ${c.kind}: "${c.dir}" — ${c.status}`)
  process.exit(1)
}
const reuse = Object.fromEntries(checks.filter(c => c.status === 'reuse').map(c => [c.kind, true]))

const kit = await loadKit({ lang, template, cacheDir: path.join(os.homedir(), '.pan', 'starter-kits'), baseUrl: opt('kits', KIT_BASE_URL) })
const x = extractKit(kit.tgz)
try {
  const created = applyKit({ kitDir: x.dir, manifest: kit.manifest, kit: kit.kit, parent, appName: name, dirs, reuse })
  if (dirs.ba) for (const k of ['test', 'sa']) if (dirs[k]) linkToBa(path.join(parent, dirs[k]), k, dirs.ba)
  for (const c of created) console.log(`✓ ${c.kind} → ${c.root}`)
  for (const k of Object.keys(reuse)) console.log(`• ${k}: reused ${path.join(parent, dirs[k])}`)
  console.log(kit.fromCache ? '(offline: used the saved copy of the starter kit)' : '')
} finally {
  x.cleanup()
}
