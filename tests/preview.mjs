import fs from 'node:fs'
import vm from 'node:vm'
import assert from 'node:assert/strict'
const code=fs.readFileSync(new URL('../tools/preview.js',import.meta.url),'utf8')
const k='org.kde.plasma.', n='org.nothinginspired.'
const expected=[n+'start',k+'icontasks',k+'panelspacer',n+'controls',k+'systemtray',k+'digitalclock']
function make(types) {
    const widgets=[]
    const panel={location:'bottom',widgets:()=>widgets.slice().reverse(),addWidget(type) {
        const w={type,get index(){return widgets.indexOf(this)},set index(i){
            widgets.splice(this.index,1); widgets.splice(i,0,this)
        }}
        widgets.push(w); return w
    }, order:()=>widgets.map(w=>w.type)}
    types.forEach(t=>panel.addWidget(t))
    return panel
}
function run(panels,width=3440,fixedPanel=false) {
    const log=[]
    vm.runInNewContext(code,{fixedPanel,panels:()=>panels,screenGeometry:()=>({width}),print:s=>log.push(s)})
    return log.join(' ')
}
for(const types of [[],expected,expected.slice().reverse(),expected.slice(1,3)]) {
    const p=make(types)
    assert.match(run([p]),/configured/)
    assert.equal(p.length,undefined)
    assert.equal(p.lengthMode,'fit')
    assert.equal(p.maximumLength,3408)
    assert.equal(p.height,60)
    assert.equal(p.opacity,'translucent')
    assert.deepEqual(p.order(),expected)
    const saved=p.widgets()
    run([p])
    assert.deepEqual(p.widgets(),saved)
}
for (const [screen,length] of [[1672,953],[1280,860],[800,768]]) {
    const panel=make([])
    run([panel],screen,true)
    assert.equal(panel.lengthMode,"custom")
    assert.equal(panel.length,length)
}
const extra=make([k+'digitalclock',k+'kickoff','extra1',k+'taskmanager','extra2'])
run([extra])
assert.deepEqual(extra.order(),[k+'kickoff',k+'taskmanager','extra1','extra2',...expected.slice(2)])
const p=make([])
run([p,extra]); assert.deepEqual(p.order(),[])
p.locked=true; run([p]); assert.deepEqual(p.order(),[])
p.locked=false; p.addWidget=()=>null
assert.throws(()=>run([p]),/Cannot add/)
