// The done test of docs/brief.md, as checks on the page itself. Run: bash scripts/verify.sh (or npm test). No install needed.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync, existsSync } from 'node:fs'

const page = existsSync('index.html') ? readFileSync('index.html', 'utf8') : ''
const hrefs = [...page.matchAll(/<a\b[^>]*\bhref\s*=\s*["']([^"']+)["']/gi)].map(m => m[1])

test('index.html exists at the repo root', () => {
  assert.ok(page.length > 0, 'index.html is missing or empty')
})

test('the page is set up for a phone screen', () => {
  assert.match(page, /<meta[^>]+name=["']viewport["'][^>]+width=device-width/i)
})

test('the menu shows at least three prices', () => {
  const prices = page.match(/(₹|&#8377;|&#x20B9;|\bRs\.?|\bINR)\s*\d+/gi) || []
  assert.ok(prices.length >= 3, `found ${prices.length} prices, expected at least 3`)
})

test('the location has an Open in Maps link', () => {
  assert.ok(hrefs.some(h => /^https:\/\/(www\.)?(google\.[a-z.]+\/maps|maps\.google\.[a-z.]+|maps\.app\.goo\.gl|goo\.gl\/maps)/i.test(h)),
    'no link to a maps address')
  assert.match(page, /open in maps/i)
})

test('there is an Order on WhatsApp button', () => {
  assert.ok(hrefs.some(h => /^https:\/\/(wa\.me\/\d{8,15}|api\.whatsapp\.com\/send\?[^"']*phone=\d{8,15})/i.test(h)),
    'no WhatsApp link with a phone number')
  assert.match(page, /order on whatsapp/i)
})
