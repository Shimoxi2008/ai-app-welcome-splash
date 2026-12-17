#!/usr/bin/env node
/**
 * Zero-dependency local settings studio server for the Antigravity Welcome Splash plugin.
 * Serves settings.html & index.html and persists edits directly to splash-config.js.
 */
import http from 'node:http'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = path.dirname(fileURLToPath(import.meta.url))
const CONFIG_PATH = path.join(ROOT, 'splash-config.js')
const PORT = Number(process.env.PORT) || 4192

const DEFAULTS = {
  text: 'Welcome Antigravity',
  font: 'cursive-vector',
  customFont: '',
  fontSize: 96,
  speed: 1,
  allowSkip: true
}

const VALID_FONTS = new Set(['cursive-vector', 'calligraphy', 'modern', 'serif', 'mono', 'custom'])

function normalize(input) {
  const src = input && typeof input === 'object' ? input : {}
  const text = typeof src.text === 'string' ? src.text.replace(/[\r\n\t]+/g, ' ').trim().slice(0, 48) : DEFAULTS.text
  const font = typeof src.font === 'string' && VALID_FONTS.has(src.font) ? src.font : DEFAULTS.font
  const customFont = typeof src.customFont === 'string' ? src.customFont.replace(/["\\<>]/g, '').trim().slice(0, 64) : ''
  const fsNum = Number(src.fontSize)
  const fontSize = Number.isFinite(fsNum) ? Math.round(Math.min(160, Math.max(40, fsNum))) : DEFAULTS.fontSize
  const spdNum = Number(src.speed)
  const speed = Number.isFinite(spdNum) ? Math.round(Math.min(2.0, Math.max(0.5, spdNum)) * 20) / 20 : DEFAULTS.speed
  const allowSkip = src.allowSkip === undefined ? DEFAULTS.allowSkip : !!src.allowSkip
  return { text: text || DEFAULTS.text, font, customFont, fontSize, speed, allowSkip }
}

function readConfig() {
  try {
    const raw = fs.readFileSync(CONFIG_PATH, 'utf8')
    const m = raw.match(/window\.SPLASH_CONFIG\s*=\s*(\{[\s\S]*?\})\s*;?/)
    if (!m) return { ...DEFAULTS }
    const parsed = Function('"use strict"; return (' + m[1] + ')')()
    return normalize(parsed)
  } catch {
    return { ...DEFAULTS }
  }
}

function writeConfig(cfg) {
  const clean = normalize(cfg)
  const content = [
    '// Shared Antigravity startup splash configuration.',
    '// Saved via Antigravity Welcome Splash visual settings studio.',
    'window.SPLASH_CONFIG = ' + JSON.stringify(clean, null, 2) + ';',
    ''
  ].join('\n')
  const tmp = CONFIG_PATH + '.tmp'
  fs.writeFileSync(tmp, content, 'utf8')
  fs.renameSync(tmp, CONFIG_PATH)
  return clean
}

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.json': 'application/json; charset=utf-8'
}

const server = http.createServer((req, res) => {
  const urlPath = decodeURIComponent((req.url || '/').split('?')[0])

  if (urlPath === '/api/config') {
    if (req.method === 'GET') {
      const body = JSON.stringify({ ok: true, config: readConfig(), defaults: DEFAULTS, file: CONFIG_PATH })
      res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' })
      res.end(body)
      return
    }
    if (req.method === 'POST') {
      let raw = ''
      req.on('data', (c) => { raw += c; if (raw.length > 32768) req.destroy() })
      req.on('end', () => {
        try {
          const payload = raw ? JSON.parse(raw) : {}
          const saved = payload.action === 'reset' ? writeConfig(DEFAULTS) : writeConfig({ ...readConfig(), ...(payload.patch || payload) })
          res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' })
          res.end(JSON.stringify({ ok: true, config: saved, defaults: DEFAULTS, file: CONFIG_PATH }))
        } catch (err) {
          res.writeHead(400, { 'Content-Type': 'application/json; charset=utf-8' })
          res.end(JSON.stringify({ ok: false, error: String(err.message || err) }))
        }
      })
      return
    }
  }

  const rel = urlPath === '/' ? 'settings.html' : urlPath.replace(/^\/+/, '')
  const filePath = path.resolve(ROOT, rel)
  if (!filePath.startsWith(ROOT)) {
    res.writeHead(403)
    res.end('Forbidden')
    return
  }
  fs.readFile(filePath, (err, data) => {
    if (err) {
      res.writeHead(404)
      res.end('Not found')
      return
    }
    res.writeHead(200, {
      'Content-Type': MIME[path.extname(filePath)] || 'application/octet-stream',
      'Cache-Control': 'no-store'
    })
    res.end(data)
  })
})

server.listen(PORT, '127.0.0.1', () => {
  console.log(`Antigravity Welcome Splash Settings Studio: http://127.0.0.1:${PORT}/settings.html`)
})
