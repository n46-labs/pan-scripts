// Bộ mẫu «Tạo dự án» của Desktop (docs/00x-prompt/105) — tải từ repo công khai n46-labs/pan-scripts (starter-kits/),
// sinh bằng đúng bộ sinh của web (scripts/build-starter-kits.mjs). Chỉ có YAML / Markdown (thiết kế + BA + Test + SA).
//
// Desktop KHÔNG tải mã về chạy: tệp này nằm sẵn trong app, chỉ dữ liệu đi qua mạng (kiểm sha256 theo manifest). Mất mạng
// thì dùng bản đã lưu (cache), chưa từng tải thì báo để người dùng chọn mẫu «Rỗng» (lệnh init có sẵn).
//
// Mẫu viết với tên PLACEHOLDER (manifest.placeholder: «Pan Starter Kit», mã PSK) — applyKit thay bằng tên người dùng nhập,
// đổi tên thư mục từng phần theo ô người dùng đặt và nối lại liên kết (.panba.yaml panui:, .pantest/.pansa ba:).
import { spawnSync } from 'node:child_process'
import crypto from 'node:crypto'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'

export const KIT_BASE_URL = 'https://raw.githubusercontent.com/n46-labs/pan-scripts/main/starter-kits'
/** Phần lấy từ bộ mẫu (Handover kiểu tài liệu tạo bằng `pan handover doc init`, không nằm trong bộ mẫu). */
export const KIT_PARTS = ['design', 'ba', 'test', 'sa']
/** Mọi loại tạo được trong hộp thoại, theo thứ tự hiện. */
export const STARTER_KINDS = ['ba', 'design', 'test', 'sa', 'handover']
/** Tệp cấu hình nhận diện từng loại (khớp workspace-links.mjs). */
export const KIND_CONFIG = { design: 'app.panui.yaml', ba: '.panba.yaml', test: '.pantest.yaml', sa: '.pansa.yaml', handover: '.panhandover.yaml' }

const TEXT_FILE = /\.(md|ya?ml|json|txt|feature|gitignore)$|(^|\/)\.[a-z]+$/i

/** Mã dự án từ tên hệ thống — cùng luật `baProjectCode` của pipeline (chữ đầu các từ, bỏ dấu). */
export function projectCode(appName, fallback = 'DUAN') {
  const plain = String(appName || fallback).normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[đĐ]/g, 'D')
  const words = plain.split(/[^A-Za-z0-9]+/).filter(Boolean)
  let code = words.map(w => w[0]).join('').toUpperCase()
  if (code.length < 2) code = (words[0] || fallback).toUpperCase().slice(0, 6)
  if (!/^[A-Z]/.test(code)) code = `P${code}`
  return code.slice(0, 10)
}

/** Tên thư mục hợp lệ trên cả Windows / macOS / Linux (một cấp, không đi ngược lên). */
export function dirNameError(name) {
  const n = String(name ?? '')
  if (!n.trim()) return 'empty'
  if (n !== n.trim() || /[<>:"/\\|?*\x00-\x1f]/.test(n) || /[. ]$/.test(n) || n === '.' || n === '..') return 'invalid'
  if (/^(con|prn|aux|nul|com\d|lpt\d)(\..*)?$/i.test(n)) return 'invalid'
  if (n.length > 80) return 'invalid'
  return null
}

/** Loại dự án của một thư mục có sẵn (theo tệp cấu hình), không phải dự án ⇒ null. */
export function kindAt(dir) {
  for (const [kind, file] of Object.entries(KIND_CONFIG)) if (fs.existsSync(path.join(dir, file))) return kind
  return null
}

/**
 * Kiểm từng dòng của hộp thoại: `ok` (thư mục chưa có) · `reuse` (đã có dự án CÙNG loại — dùng lại, chỉ nối liên kết) ·
 * `exists` (đã có thư mục khác loại / không rỗng) · `duplicate` (trùng tên dòng khác) · `empty` / `invalid`.
 */
export function checkTargets(parent, items) {
  const seen = new Map()
  for (const it of items) {
    const key = String(it.dir ?? '').trim().toLowerCase() // macOS / Windows không phân biệt hoa thường
    seen.set(key, (seen.get(key) ?? 0) + 1)
  }
  return items.map(it => {
    const err = dirNameError(it.dir)
    if (err) return { kind: it.kind, dir: it.dir, status: err }
    if (seen.get(it.dir.trim().toLowerCase()) > 1) return { kind: it.kind, dir: it.dir, status: 'duplicate' }
    const target = path.join(parent, it.dir)
    if (!fs.existsSync(target)) return { kind: it.kind, dir: it.dir, status: 'ok' }
    const kind = kindAt(target)
    if (kind === it.kind) return { kind: it.kind, dir: it.dir, status: 'reuse' }
    const empty = fs.statSync(target).isDirectory() && fs.readdirSync(target).filter(f => f !== '.DS_Store').length === 0
    return { kind: it.kind, dir: it.dir, status: empty ? 'ok' : 'exists' }
  })
}

const sha256 = buf => crypto.createHash('sha256').update(buf).digest('hex')

/**
 * Lấy bộ mẫu `<lang>-<template>`: mạng trước (manifest + tgz, kiểm sha256), lỗi mạng thì bản đã lưu trong `cacheDir`.
 * Trả `{ tgz: Buffer, manifest, kit, fromCache }`, không có bản nào ⇒ ném `STARTER_KIT_UNAVAILABLE`.
 */
export async function loadKit({ lang, template, cacheDir, baseUrl = KIT_BASE_URL, fetchImpl = fetch, timeoutMs = 20_000 }) {
  const id = `${lang}-${template}`
  const manifestFile = path.join(cacheDir, 'manifest.json')
  try {
    const res = await fetchImpl(`${baseUrl}/manifest.json`, { signal: AbortSignal.timeout(timeoutMs) })
    if (!res.ok) throw new Error(`manifest ${res.status}`)
    const manifest = await res.json()
    const kit = manifest?.kits?.find(k => k.id === id)
    if (!kit) throw new Error(`no kit ${id}`)
    const cached = path.join(cacheDir, kit.file)
    if (fs.existsSync(cached) && sha256(fs.readFileSync(cached)) === kit.sha256) {
      fs.writeFileSync(manifestFile, JSON.stringify(manifest))
      return { tgz: fs.readFileSync(cached), manifest, kit, fromCache: false }
    }
    const r = await fetchImpl(`${baseUrl}/${encodeURIComponent(kit.file)}`, { signal: AbortSignal.timeout(timeoutMs * 3) })
    if (!r.ok) throw new Error(`kit ${r.status}`)
    const tgz = Buffer.from(await r.arrayBuffer())
    if (sha256(tgz) !== kit.sha256) throw new Error('sha256 mismatch')
    fs.mkdirSync(cacheDir, { recursive: true })
    fs.writeFileSync(cached, tgz)
    fs.writeFileSync(manifestFile, JSON.stringify(manifest))
    return { tgz, manifest, kit, fromCache: false }
  } catch (error) {
    try {
      const manifest = JSON.parse(fs.readFileSync(manifestFile, 'utf8'))
      const kit = manifest.kits.find(k => k.id === id)
      const tgz = fs.readFileSync(path.join(cacheDir, kit.file))
      if (sha256(tgz) === kit.sha256) return { tgz, manifest, kit, fromCache: true }
    } catch {
      // không có bản lưu
    }
    const e = new Error(`STARTER_KIT_UNAVAILABLE ${error?.message ?? error}`)
    e.code = 'STARTER_KIT_UNAVAILABLE'
    throw e
  }
}

/** Giải nén tgz vào thư mục tạm (tar có sẵn trên macOS, Linux, Windows 10+). */
export function extractKit(tgz, tar = 'tar') {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'pan-starter-'))
  const file = path.join(dir, 'kit.tgz')
  fs.writeFileSync(file, tgz)
  const out = path.join(dir, 'kit')
  fs.mkdirSync(out)
  const r = spawnSync(tar, ['-xzf', file, '-C', out], { windowsHide: true })
  if (r.status !== 0) throw new Error(`STARTER_KIT_EXTRACT ${String(r.stderr || '').slice(-300)}`)
  return { dir: out, cleanup: () => fs.rmSync(dir, { recursive: true, force: true }) }
}

function walk(dir, out = []) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name)
    if (e.isDirectory()) walk(p, out)
    else out.push(p)
  }
  return out
}

const esc = s => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')

/**
 * Bảng thay chữ khi đưa bộ mẫu vào thư mục người dùng: tên hệ thống, mã dự án, đường dẫn giữa các phần
 * (`../<thư mục mẫu>` và `repos/<thư mục mẫu>` → tên mới). Thứ tự: chuỗi dài trước.
 */
export function replacementsFor({ placeholder, appName, dirs, kitDirs }) {
  const pairs = [[placeholder.name, appName], [placeholder.name.toUpperCase(), appName.toLocaleUpperCase('vi')]]
  const code = projectCode(appName)
  if (placeholder.code && code !== placeholder.code) pairs.push([placeholder.code, code])
  for (const [part, from] of Object.entries(kitDirs)) {
    const to = dirs[part]
    if (!to || to === from) continue
    pairs.push([`../${from}/`, `../${to}/`], [`../${from}`, `../${to}`], [`repos/${from}`, to])
  }
  return pairs
}

/** Áp bảng thay chữ lên một chuỗi (mã dự án chỉ thay trọn từ — không chạm chữ khác có chứa «PSK»). */
export function rewriteText(text, pairs, placeholderCode) {
  let out = text
  for (const [from, to] of pairs) {
    if (from === placeholderCode) out = out.replace(new RegExp(`(?<![A-Za-z0-9])${esc(from)}(?![A-Za-z0-9])`, 'g'), to)
    else out = out.split(from).join(to)
  }
  return out
}

/** Đổi mã dự án trong từng đoạn đường dẫn (chỉ trọn từ, như nội dung). */
export function rewritePath(rel, fromCode, toCode) {
  if (!fromCode || fromCode === toCode) return rel
  const re = new RegExp(`(?<![A-Za-z0-9])${esc(fromCode)}(?![A-Za-z0-9])`, 'g')
  return rel.split(path.sep).map(seg => seg.replace(re, toCode)).join(path.sep)
}

/**
 * Đưa các phần đã chọn của bộ mẫu (đã giải nén ở `kitDir`) vào `parent/<dirs[part]>`. Phần `reuse` (đã có dự án cùng
 * loại) bỏ qua, chỉ được nối liên kết. Trả danh sách thư mục đã tạo.
 */
export function applyKit({ kitDir, manifest, kit, parent, appName, dirs, reuse = {} }) {
  const kitDirs = kit.parts // { design: 'design-backoffice', ba: 'ba', ... }
  const pairs = replacementsFor({ placeholder: manifest.placeholder, appName, dirs, kitDirs })
  const created = []
  for (const part of KIT_PARTS) {
    if (!dirs[part] || reuse[part] || !kitDirs[part]) continue
    const src = path.join(kitDir, kitDirs[part])
    const dest = path.join(parent, dirs[part])
    fs.mkdirSync(dest, { recursive: true })
    for (const file of walk(src)) {
      const rel = path.relative(src, file)
      // Mã dự án có cả trong TÊN thư mục / tệp (modules/PSK/SCR-PSK-001.md) — đổi theo, không thì pan ba check báo lệch.
      const to = path.join(dest, rewritePath(rel, manifest.placeholder.code, projectCode(appName)))
      fs.mkdirSync(path.dirname(to), { recursive: true })
      if (TEXT_FILE.test(rel.split(path.sep).join('/'))) fs.writeFileSync(to, rewriteText(fs.readFileSync(file, 'utf8'), pairs, manifest.placeholder.code))
      else fs.copyFileSync(file, to)
    }
    created.push({ kind: part, root: dest })
  }
  return created
}

/** Ghi / sửa dòng liên kết tới BA (`ba: ../<thư mục BA>`) của Test / SA / Handover — có thì thay, chưa có thì thêm. */
export function linkToBa(dir, kind, baDir) {
  const file = path.join(dir, KIND_CONFIG[kind])
  if (!fs.existsSync(file)) return
  const text = fs.readFileSync(file, 'utf8')
  const line = `ba: ../${baDir}`
  const next = /^ba:.*$/m.test(text) ? text.replace(/^ba:.*$/m, line) : `${text.replace(/\n?$/, '\n')}${line}\n`
  if (next !== text) fs.writeFileSync(file, next)
}

/** BA dùng lại có sẵn ⇒ thêm thiết kế mới vào `design:` của nó nếu chưa có (không đụng các dòng khác). */
export function linkBaToDesign(baRoot, designDir) {
  const file = path.join(baRoot, KIND_CONFIG.ba)
  if (!fs.existsSync(file)) return
  const text = fs.readFileSync(file, 'utf8')
  const rel = `../${designDir}/app.panui.yaml`
  if (text.includes(rel)) return
  const next = /^design:\s*$/m.test(text)
    ? text.replace(/^design:\s*$/m, `design:\n  - panui: ${rel}`)
    : `${text.replace(/\n?$/, '\n')}design:\n  - panui: ${rel}\n`
  fs.writeFileSync(file, next)
}
