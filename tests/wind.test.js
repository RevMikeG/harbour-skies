const fs = require("fs"), vm = require("vm"), assert = require("assert");
function load(file) {
    const context = {qsTr: s => s};
    vm.createContext(context);
    vm.runInContext(fs.readFileSync(file, "utf8").replace(/^\.pragma library\s*/, ""), context);
    return context;
}
const weather = load("qml/components/Weather.js");
for (const [degrees, label] of [[0,"N"],[45,"NE"],[90,"E"],[180,"S"],[225,"SW"],[270,"W"],[360,"N"]]) {
    assert.equal(weather.direction(degrees), label);
}
for (const missing of [null,undefined,NaN,Infinity,-1,361,"90",""]) {
    assert.equal(weather.direction(missing), "—");
    assert.equal(weather.knownDirection(missing), false);
}
const met = load("qml/providers/MetOffice.js");
const wrap = timeSeries => ({features:[{properties:{timeSeries}}]});
const now = Date.parse("2026-12-10T20:30:00Z");
const metHour = {time:"2026-12-10T21:00Z",windSpeed10m:10,windDirectionFrom10m:0,windGustSpeed10m:15};
const metDay = {time:"2026-12-10T00:00Z",midday10MWindSpeed:12,midday10MWindDirection:225,midday10MWindGust:18};
let result = met.parse(wrap([metHour]),wrap([metDay]),now);
assert.equal(result.hourly[0].windDirection,0);
assert.equal(result.daily[0].windDirection,225);
assert(Math.abs(result.hourly[0].wind-22.36936292)<0.00001);
assert(Math.abs(result.daily[0].gusts-40.264853256)<0.00001);
result=met.parse(wrap([{time:metHour.time}]),wrap([{time:metDay.time}]),now);
assert.equal(result.hourly[0].windDirection,null);
assert.equal(result.daily[0].windDirection,null);
assert.equal(result.daily[0].gusts,null);

// Evaluate the actual QML provider's pure field/parseForecast functions.
const qml=fs.readFileSync("qml/providers/OpenMeteo.qml","utf8");
const start=qml.indexOf("    function field("), end=qml.lastIndexOf("\n}");
assert(start>=0 && end>start);
const open={qsTr:s=>s};vm.createContext(open);
vm.runInContext(qml.slice(start,end),open);
const data={
    current:{time:"2026-12-10T21:00"},
    hourly:{time:["2026-12-10T21:00","2026-12-10T22:00"],wind_speed_10m:[0,12],wind_direction_10m:[0,null],wind_gusts_10m:[5,20]},
    daily:{time:["2026-12-10"],wind_speed_10m_max:[25],wind_direction_10m_dominant:[270],wind_gusts_10m_max:[32]},
    utc_offset_seconds:0
};
result=open.parseForecast(data);
assert.equal(result.hourly[0].wind,0);
assert.equal(result.hourly[0].windDirection,0);
assert.equal(result.hourly[1].windDirection,null);
assert.equal(result.daily[0].wind,25);
assert.equal(result.daily[0].windDirection,270);
assert.equal(result.daily[0].gusts,32);
delete data.hourly.wind_direction_10m;
delete data.daily.wind_direction_10m_dominant;
result=open.parseForecast(data);
assert.equal(result.hourly[0].windDirection,null);
assert.equal(result.daily[0].windDirection,null);
assert(qml.includes("wind_speed_10m,wind_direction_10m,wind_gusts_10m,is_day"));
assert(qml.includes("wind_speed_10m_max,wind_direction_10m_dominant,wind_gusts_10m_max"));
console.log("Wind forecast fixtures passed");
