const fs=require("fs"),assert=require("assert"),path=require("path");
function walk(dir){return fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(dir,e.name)):[path.join(dir,e.name)]);}
const icons=new Set();
for(const file of walk("qml").filter(p=>p.endsWith(".qml"))){
 const s=fs.readFileSync(file,"utf8");
 for(const m of s.matchAll(/image:\/\/theme\/([a-zA-Z0-9_-]+)/g))icons.add(m[1]);
}
assert.deepStrictEqual([...icons].sort(),["icon-cover-refresh"]);
const warnings=fs.readFileSync("qml/providers/Warnings.qml","utf8");
assert(!warnings.includes('qsTr(" UK warning")'));
assert(warnings.includes('qsTr("%n UK warning for this location", "", localWarnings.length)'));
assert(warnings.includes('qsTr("%n UK warnings for this location", "", localWarnings.length)'));
const ts=fs.readFileSync("translations/harbour-skies-de.ts","utf8");
for(const s of ["%n UK warning for this location","%n UK warnings for this location","+%n more warning update","+%n more warning updates"]){
 const entry=ts.split('<message numerus="yes">').find(e=>e.startsWith("<source>"+s+"</source>"));
 assert(entry&&entry.split("</message>")[0].match(/<numerusform>/g).length===2);
}
assert(fs.readFileSync("qml/pages/ForecastPage.qml","utf8").includes("OpacityAnimator"));
assert(fs.readFileSync("qml/components/ForecastGraph.qml","utf8").includes("rainColor: Theme.highlightColor"));
console.log("Technical quality source checks passed");
