// Rebuild the README gallery from the actual installed artwork, excluding aliases.
import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
const apps = fileURLToPath(new URL('../share/icons/NothingMono/scalable/apps/',import.meta.url))
const hub = JSON.parse(fs.readFileSync(new URL('../share/icons/NothingMono/flathub.json',import.meta.url)))
const added = new Set([...Object.keys(hub), ...Object.values(hub)])
const files = fs.readdirSync(apps).filter(f => f.endsWith('.svg')).map(f => f.slice(0,-4)).sort()
const ordered = [...files.filter(id => !added.has(id)), ...Object.keys(hub)]
const seen = new Set()
const tiles = []
for (const name of ordered) {
  const markup = fs.readFileSync(apps+name+'.svg','utf8').trim()
  if (seen.has(markup)) continue
  seen.add(markup)
  const i = tiles.length
  const body = markup.slice(markup.indexOf('>')+1, markup.lastIndexOf('</svg>')).trim()
  tiles.push(`<g transform="translate(${12+i%15*72} ${12+Math.floor(i/15)*72})"><title>${name}</title>\n${body}\n</g>`)
}
const height = Math.ceil(tiles.length/15)*72+16
fs.writeFileSync(new URL('../docs/mono.svg',import.meta.url),
  `<svg xmlns="http://www.w3.org/2000/svg" width="1096" height="${height}" viewBox="0 0 1096 ${height}">\n<title>Nothing Mono · ${tiles.length} icons</title>\n<rect width="1096" height="${height}" rx="20" fill="#303136"/>\n${tiles.join('\n')}\n</svg>\n`)
console.log(tiles.length)
