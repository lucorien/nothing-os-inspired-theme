import fs from 'node:fs'
import vm from 'node:vm'
import assert from 'node:assert/strict'
const code = fs.readFileSync(new URL('../tools/preview.js',import.meta.url),'utf8')
const widgets = [{type:'org.kde.plasma.kickoff'}, {type:'org.kde.plasma.systemtray', index:1}]
const panel = {location:'bottom', widgets:()=>widgets, addWidget(type){const w={type}; widgets.push(w); return w}}
const run = panels => vm.runInNewContext(code,{panels:()=>panels,screenGeometry:()=>({width:3440}),print:()=>{}})
run([panel,panel])
assert.equal(widgets.length,2)
run([panel])
run([panel])
assert.equal(widgets.length,3)
assert.equal(widgets[2].index,1)
assert.equal(widgets[2].type,'org.nothinginspired.controls')
assert.equal(panel.length,2718)
assert.equal(panel.opacity,'translucent')
