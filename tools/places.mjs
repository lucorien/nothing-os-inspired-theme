// Source for the Dolphin places icons. Run with "node tools/places.mjs".
import {mkdirSync, writeFileSync} from "node:fs"
import {fileURLToPath} from "node:url"
import {join} from "node:path"
const base=fileURLToPath(new URL("../share/icons/NothingMono/scalable/places/",import.meta.url))
mkdirSync(base,{recursive:true})
const fg="#dedfe2", ink="#26272b"
const rect=(x,y,w,h,r,c)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${c}"/>`
const dot=(x,y,r,c=ink)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/>`
const fill=(d,c=ink)=>`<path d="${d}" fill="${c}"/>`
const line=(d,w=3.5,c=ink)=>`<path d="${d}" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" fill="none"/>`
const folder=fill("M5 18Q5 11 12 11H25L32 18H52Q59 18 59 23H5Z","#909197") + fill("M5 26H59V47Q59 54 52 54H12Q5 54 5 47Z",fg)
function icon(names,art) {
    const src = `<svg xmlns="http://www.w3.org/2000/svg" height="64" width="64" viewBox="0 0 64 64">\n${art}\n</svg>\n`
    for(const name of names.split(" ")) writeFileSync(join(base,name+".svg"),src)
}
icon("folder inode-directory folder-grey folder-gray",folder)
icon("folder-download folder-downloads",folder+line("M32 32V47M25 40L32 47L39 40"))
icon("folder-documents",folder+line("M24 34H40M24 40H40M24 46H33",3))
icon("folder-desktop user-desktop",folder+rect(20,31,24,15,3,ink)+rect(23,34,18,9,1,fg)+line("M28 49H36",2.5))
icon("folder-image folder-pictures folder-photos",folder+fill("M18 47L27 34L34 42L39 37L47 47Z")+dot(38,33,3))
icon("folder-video folder-videos",folder+fill("M26 31L42 40L26 49Z"))
icon("folder-music folder-sound",folder+line("M29 44V34L40 32V42",3)+dot(26,45,4)+dot(37,43,4))
icon("folder-publicshare folder-remote",folder+line("M38 33L26 40L38 47",3)+dot(38,33,4)+dot(26,40,4)+dot(38,47,4))
icon("folder-templates",folder+rect(22,32,8,7,1,ink)+rect(34,32,8,7,1,ink)+rect(22,42,8,7,1,ink)+rect(34,42,8,7,1,ink))
icon("folder-development folder-code",folder+line("M26 34L20 40L26 46M38 34L44 40L38 46M34 32L30 48",3))
icon("folder-games folder-game",folder+rect(18,33,28,15,7,ink)+line("M23 40H29M26 37V43",2.1,fg)+dot(36,42,1.7,fg)+dot(40,38,1.7,fg))
icon("folder-favorites folder-favourite",folder+fill("M32 49L22 40C17 32 27 28 32 34C37 28 47 32 42 40Z"))
icon("folder-cloud folder-owncloud folder-nextcloud",folder+fill("M24 47C16 47 16 36 24 36C25 27 39 27 40 37C48 36 49 47 41 47Z"))
icon("folder-locked folder-encrypted",folder+rect(23,37,18,12,3,ink)+line("M27 37V35A5 5 0 0 1 37 35V37",3))
icon("user-home folder-home",fill("M6 30L32 8L58 30L54 35L51 32V54H38V38H26V54H13V32L10 35Z",fg))
// A generic network.svg shadows network-* status icons in KIconLoader.
icon("network-workgroup network-server",dot(32,32,24,fg)+dot(32,32,20,ink)+line("M10 32H54M32 10C18 18 18 46 32 54C46 46 46 18 32 10Z",3.4,fg))
icon("user-trash",line("M12 17H52M25 10H39M17 24L20 53H44L47 24M27 27V44M37 27V44",4.2,fg))
icon("user-trash-full",line("M11 19L50 10M23 9L35 6",4.3,fg)+fill("M16 23H48L45 54H19Z",fg)+line("M27 31V45M37 31V45",3.8))
icon("document-open-recent folder-recent",dot(32,32,24,fg)+dot(32,32,19,ink)+line("M32 18V32L42 39",4.4,fg))

// MIME fallback artwork only. Leave file associations and thumbnail handling to KDE.
const mime=join(base,"../mimetypes")
mkdirSync(mime,{recursive:true})
const page=fill("M17 5H37L53 21V53Q53 59 47 59H17Q11 59 11 53V11Q11 5 17 5Z",fg)
    +fill("M37 5V16Q37 21 42 21H53Z","#909197")
function documentIcon(names,art) {
    const svg='<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">\n'+page+art+'</svg>\n'
    for(const name of names.split(" ")) writeFileSync(join(mime,name+".svg"),svg)
}
documentIcon("unknown application-x-generic application-x-zerosize",line("M21 33H43M21 41H35",3))
documentIcon("application-octet-stream application-x-binary",line("M21 31h5v7h-5zM32 31v7M39 31h4v7h-4zM22 44v5M29 44h5v5h-5zM42 44v5",2.5))
documentIcon("text-plain text-x-generic",line("M21 28H43M21 36H43M21 44H34",3))
documentIcon("application-zip application-x-7z-compressed application-x-tar application-x-compressed-tar application-x-rar",line("M30 14h3M27 19h3M30 24h3M27 29h3M26 35h9v10h-9Z",3))
documentIcon("application-json application-xml text-x-script",line("M25 29l-7 8 7 8M39 29l7 8-7 8M35 26l-6 22",3))
documentIcon("application-x-executable application-x-ms-dos-executable",fill("M25 26L44 37L25 48Z"))
