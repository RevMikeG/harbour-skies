const fs=require("fs"),vm=require("vm"),assert=require("assert");
const c={};vm.createContext(c);
for(const p of ["qml/providers/Solar.js","qml/components/GraphScale.js"])
    vm.runInContext(fs.readFileSync(p,"utf8").replace(/^\.pragma library\s*/,""),c);
const w=c.solarTimes("2026-12-10",53.91,-1.99);
assert(Math.abs(Date.parse(w.sunrise+"Z")-Date.parse("2026-12-10T08:14:00Z"))<=180000);
assert(Math.abs(Date.parse(w.sunset+"Z")-Date.parse("2026-12-10T15:46:00Z"))<=180000);
assert.equal(c.solarTimes("2026-06-21",78.22,15.65).solarStatus,"polar-day");
assert.equal(c.solarTimes("2026-12-10",78.22,15.65).solarStatus,"polar-night");
assert.equal(c.solarTimes("2026-03-20",0,179).sunrise.substring(0,10),"2026-03-19");
assert(c.graphScale([null,-3,8],"temperature").low<=-3);
assert(c.graphScale([null,-3,8],"temperature").high>=8);
assert.equal(c.graphScale([0,5],"rain").high,100);
assert(c.graphScale([2,2],"temperature").high>2);
assert.equal(c.graphScale([null],"temperature"),null);
console.log("Solar and graph scale fixture tests passed");
