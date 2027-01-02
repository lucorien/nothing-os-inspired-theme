import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import vm from "node:vm"
const base = new URL("../share/plasma/plasmoids/org.nothinginspired.start/contents/ui/",import.meta.url)
const icons = readFileSync(new URL("AppIcons.js",base),"utf8").replace(/^\.pragma library/,"")
const view = readFileSync(new URL("StartView.qml",base),"utf8")
const applications = Array.from({length:1000},(_,i)=>({label:"Łączność "+i}))
const context = vm.createContext({applications})
vm.runInContext(icons+"\nconst Icons = {normalized}", context)
const build = view.match(/property var searchLabels: (.*)/)[1]
const filter = view.match(/return (applications\.filter.*)/)[1]
const run = new vm.Script("term => "+filter).runInContext(context)
const terms = ["l","la","lac","lacz","lacznosc 9","lacznosc 99","missing"]
const normalize = context.normalized
const before = term => applications.filter(item => normalize(item.label).includes(term))
for (let i=0;i<2;i++) {
    vm.runInContext("var labels = "+build,context)
    for (const term of terms) assert.deepEqual(run(term),before(term))
    applications[0].label = "Missing"
}
for (const fn of [before,run]) {
    const start = performance.now()
    for (let i=0;i<30;i++) for(const term of terms) fn(term)
    console.log(fn===before?"Original":"Indexed",performance.now()-start,"ms")
}
