import fs from 'node:fs'
import vm from 'node:vm'
import assert from 'node:assert/strict'
const code = fs.readFileSync(new URL('../tools/widgets.js', import.meta.url),'utf8')
const widgets = []
const desktop = {
    widgets: () => widgets.slice(),
    addWidget(type,x,y,w,h) {
        const item = {type,x,y,w,h,remove(){widgets.splice(widgets.indexOf(this),1)}}
        widgets.push(item)
        return item
    }
}
function run() {
    vm.runInNewContext(code, {
        desktopForScreen: i => {assert.equal(i,0); return desktop},
        screenGeometry: () => ({width:1920,height:1080}), print() {}
    })
}
const old = desktop.addWidget('org.nothinginspired.controls')
desktop.locked = true
assert.throws(run)
desktop.locked = false
const add = desktop.addWidget
desktop.addWidget = () => null
assert.throws(run)
assert.deepEqual(widgets,[old])
old.locked = true
desktop.addWidget = () => assert.fail('unexpected widget creation')
assert.throws(run, /locked widget/)
old.locked = false
desktop.addWidget = (type,...args) => type.endsWith('.clock') ? null : add(type,...args)
assert.throws(run, /clock/)
assert.deepEqual(widgets,[old])
desktop.addWidget = add
run()
assert.deepEqual(widgets.map(w=>w.type),['org.nothinginspired.monitor','org.nothinginspired.clock'])
assert.deepEqual(widgets.map(w=>[w.x,w.y,w.w,w.h]),[[1486,24,410,212],[1486,248,410,212]])
const saved = widgets.slice()
desktop.addWidget(saved[0].type)
run()
assert.deepEqual(widgets,saved)
const arrange=fs.readFileSync(new URL('../tools/arrange.js', import.meta.url),'utf8')
const other=desktop.addWidget('third-party')
for(const w of widgets) w.geometry={x:1,y:2,width:3,height:4}
vm.runInNewContext(arrange,{desktopForScreen:()=>desktop,screenGeometry:()=>({width:1920,height:1080}),print(){}})
assert.equal(saved[1].geometry.y-saved[0].geometry.y-saved[0].geometry.height,12)
assert.deepEqual(other.geometry,{x:1,y:2,width:3,height:4})
assert.equal(widgets.length,3)
