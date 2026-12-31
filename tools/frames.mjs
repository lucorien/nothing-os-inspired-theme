// Rebuild the Plasma SVG assets with "node tools/frames.mjs".
// Each region has its own bounds so that Plasma can stretch the edges.
import {mkdirSync, writeFileSync} from "node:fs"
import {fileURLToPath} from "node:url"
import {dirname, join} from "node:path"

const base = fileURLToPath(new URL("../share/plasma/desktoptheme/NothingInspired/",import.meta.url))
const defs = `<defs><style id="current-color-scheme" type="text/css">
.ColorScheme-Background {color:#131313;}
.ColorScheme-Text {color:#f6f5f4;}
.ColorScheme-Highlight {color:#ff6467;}
</style></defs>`

const style = (role, alpha) => role === "mask" ? 'fill="#000"' :
    `class="ColorScheme-${role}" fill="currentColor" fill-opacity="${alpha}"`
const box = (x,y,w,h,attrs) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" ${attrs}/>`
function frame(prefix, start, radius, mx, my, bg, border, edgeOnly="") {
    const s = 24, l = start+radius, t = 8+radius, r = l+s, b = t+s
    const items = []
    function add(id, body) {
        items.push(`<g id="${prefix}${id}">${body}</g>`)
    }
    const rim = (position) => {
        if (typeof border === "number") return style("Text",border)
        const alpha = position === "top" ? border.top : position === "bottom" ? border.bottom : border.side
        return `fill="#ffffff" fill-opacity="${alpha}"`
    }
    add("center", box(l,t,s,s,bg))
    for (const [name,y] of [["top",8],["bottom",b]]) {
        const rule = name === "top" ? y : y+radius-1
        add(name, box(l,y,s,radius,bg) +
            (border && (!edgeOnly || edgeOnly===name) ? box(l,rule,s,1,rim(name)) : ""))
    }
    for (const [name,x] of [["left",start],["right",r]]) {
        const rule = name === "left" ? x : x+radius-1
        add(name, box(x,t,radius,s,bg) +
            (border && !edgeOnly ? box(rule,t,1,s,rim(name)) : ""))
    }
    for (const [v,cy,dy] of [["top",t,-1],["bottom",b,1]]) {
        for (const [h,cx,dx] of [["left",l,-1],["right",r,1]]) {
            const sweep = dx===dy ? 1 : 0
            const d = radius, q = radius-1
            const outer = `M${cx+dx*d} ${cy}A${d} ${d} 0 0 ${sweep} ${cx} ${cy+dy*d}`
            const inner = `L${cx} ${cy+dy*q}A${q} ${q} 0 0 ${1-sweep} ${cx+dx*q} ${cy}Z`
            add(v+h,`<path d="${outer}L${cx} ${cy}Z" ${bg}/>` +
                (border && !edgeOnly ? `<path d="${outer}${inner}" ${rim(v)}/>` : ""))
        }
    }
    for (const [i,name] of ["top","bottom","left","right"].entries()) {
        items.push(box(start+i*15,82,i<2?2:mx,i<2?my:2,
            `id="${prefix}hint-${name}-margin" fill="#e32c32"`))
    }
    items.push(box(start,102,2,2,`id="${prefix}hint-stretch-borders" fill="#e32c32"`))
    return items.join("\n")
}
function save(file,content) {
    const path = join(base,file+".svg")
    mkdirSync(dirname(path),{recursive:true})
    writeFileSync(path,`<svg xmlns="http://www.w3.org/2000/svg" width="360" height="${file.endsWith("tasks")?672:112}" viewBox="0 0 360 ${file.endsWith("tasks")?672:112}">\n${defs}\n${content}\n</svg>\n`)
}
function surface(file, radius, mx, my, alpha) {
    // Put the alpha on the surface only. Masks, launchers and text stay opaque.
    const glass = alpha < 1
    const tint = file.endsWith("panel-background") ? "#08090c" : "#09090b"
    const fill = glass ? `fill="${tint}" fill-opacity="${alpha}"` : style("Background",alpha)
    const rim = glass ? {top:0.30, side:0.18, bottom:0.11} : 0.16
    let source = frame("",6,radius,mx,my,fill,rim) + "\n" +
        frame("mask-",94,radius,mx,my,style("mask",1),0)
    if (file.endsWith("panel-background")) {
        source += "\n" + frame("floating-",182,radius,8,8,fill,rim) +
            "\n" + frame("floating-mask-",270,radius,8,8,style("mask",1),0)
    }
    save(file,source)
}
for (const [file,radius,mx,my,alpha] of [
    ["widgets/panel-background",22,10,5,0.58],
    ["dialogs/background",22,13,13,0.55],
    ["widgets/background",22,14,14,0.56],
    ["widgets/tooltip",12,11,8,0.66]
]) {
    surface(file,radius,mx,my,alpha)
    surface("opaque/"+file,radius,mx,my,1)
    surface("translucent/"+file,radius,mx,my,alpha)
    surface("solid/"+file,radius,mx,my,1)
}
save("widgets/plasmoidheading",
    frame("header-",6,10,8,7,style("Background",0.001),0.14,"bottom") + "\n" +
    frame("footer-",94,10,8,7,style("Background",0.001),0.14,"top"))

// Plasma task frames. The unprefixed south layout is also the fallback.
const states = ["normal","focus","minimized","hover","attention","progress"]
const sides = ["bottom","top","left","right"]
const tasks = states.flatMap((state,row) => sides.map((edge,col) => {
    const prefix = ["","north-","west-","east-"][col]+state+"-"
    const active = state==="focus" || state==="attention" || state==="progress"
    const fill = style("Highlight",state==="progress" ? 0.28 : 0)
    const alpha = ({hover:1, focus:0.80, attention:0.92})[state]
    const disc = alpha ? '<circle cx="25" cy="27" r="12" fill="#328bff" fill-opacity="'+alpha+'"/>' : ""
    const horizontal = col<2
    const x = horizontal ? 25 : col===2 ? 9.5 : 40.5
    const y = horizontal ? (col===0 ? 42.5 : 11.5) : 27
    const dot = state==="progress" || state==="hover" ? "" :
        '<circle cx="'+x+'" cy="'+y+'" r="2.25" '+style(active?"Highlight":"Text",state==="minimized"?0.48:1)+'/>'
    const body = frame(prefix,6,7,horizontal?7:5,horizontal?5:7,fill,0)
        .replace(new RegExp('(<g id="'+prefix+'center">.*?)(</g>)'), '$1'+disc+'$2')
        .replace(new RegExp('(<g id="'+prefix+edge+'">.*?)(</g>)'), '$1'+dot+'$2')
    return '<g transform="translate('+col*80+' '+row*112+')">'+body+'</g>'
})).join("\n")
save("widgets/tasks",tasks)
