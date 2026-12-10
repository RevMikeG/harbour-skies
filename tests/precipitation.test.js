const fs=require("fs"),vm=require("vm"),assert=require("assert");
const c={};vm.createContext(c);
for(const p of ["qml/components/Precipitation.js","qml/components/GraphScale.js","qml/providers/MetOffice.js"])
vm.runInContext(fs.readFileSync(p,"utf8").replace(/^\.pragma library\s*/,""),c);
assert.equal(c.format(0),"0.0 mm");assert.equal(c.format(null),"—");assert.equal(c.format(-1),"—");
const h=[{time:"2026-12-11T00:00",precipitation:0.2},{time:"2026-12-11T01:00",precipitation:0},{time:"2026-12-11T02:00",precipitation:null}];
assert.equal(c.dayHours(h,"2026-12-10").length,1);assert.equal(c.summary(h).count,2);assert.equal(c.summary(h).total,0.2);assert.equal(c.summary(h).complete,false);
assert.equal(c.summary([{precipitation:null}]).total,null);
assert.equal(c.graphScale([0,0],"amount").low,0);assert(c.graphScale([0.1,0.3],"amount").high>=0.3);assert(c.graphScale([15],"amount").high>=15);
const wrap=timeSeries=>({features:[{properties:{timeSeries}}]});
const r=c.parse(wrap([{time:"2026-12-10T21:00Z",totalPrecipAmount:1.2},{time:"2026-12-10T22:00Z",totalPrecipAmount:0},{time:"2026-12-10T23:00Z"}]),wrap([{time:"2026-12-10T00:00Z"}]),Date.parse("2026-12-10T20:30:00Z"));
assert.equal(r.hourly[0].precipitation,1.2);assert.equal(r.hourly[1].precipitation,0);assert.equal(r.hourly[2].precipitation,null);
console.log("Precipitation tests passed");
