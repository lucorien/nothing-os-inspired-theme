import vm from 'node:vm';
import fs from 'node:fs';
import assert from 'node:assert/strict';
const script=fs.readFileSync(new URL('../share/kwin/scripts/nothingglass/contents/code/main.js',import.meta.url),'utf8');
const win=(id,attrs={})=>({resourceClass:id,normalWindow:true,opacity:1,...attrs});
const existing = [win('org.kde.dolphin'),win('steam'),win('plasmashell')];
let added, mode = 'fallback';
function readConfig(key) {
    assert.equal(key, 'WindowMode');
    return mode;
}
vm.runInNewContext(script,{readConfig,workspace:{stackingOrder:existing, windowAdded:{connect(f){added=f;}}}});
assert.deepEqual(existing.map(x=>x.opacity),[.78,1,1]);
for (const w of [win('Dolphin'),win('systemsettings6'),win('',{desktopFileName:'org.kde.systemsettings.desktop'})]) {
    added(w); added(w); assert.equal(w.opacity,.78);
}
for (const w of [win('dolphin-emu'), win('org.kde.konsole'),win('systemsettings',{dialog:true}),
    win('dolphin',{popupWindow:true}),win('org.kde.dolphin',{fullScreen:true}),win('dolphin',{opacity:.6})]) {
    const original=w.opacity;
    added(w); assert.equal(w.opacity,original);
}
mode = 'kvantum';
for (const w of [win('systemsettings'),win('org.kde.systemsettings6.desktop'),
                 win('',{resourceName:'systemsettings5'})]) {
    added(w); added(w); assert.equal(w.opacity,.84);
}
for (const w of [win('org.kde.dolphin'),win('steam'),win('systemsettings',{opacity:.7}),
                 win('systemsettings',{dialog:true}),win('systemsettings',{popupWindow:true})]) {
    const original=w.opacity;
    added(w); assert.equal(w.opacity,original);
}
console.log('KWin selection and opacity checks passed.');
