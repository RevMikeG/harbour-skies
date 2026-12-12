const fs=require("fs"),vm=require("vm"),assert=require("assert");
const c={};vm.createContext(c);vm.runInContext(fs.readFileSync("qml/components/ForecastUI.js","utf8").replace(/^\.pragma library\s*/,""),c);
assert.equal(c.uvCategory(null),null);assert.equal(c.uvCategory(-1),null);assert.equal(c.uvCategory(0).label,"Low");assert.equal(c.uvCategory(3).label,"Moderate");assert.equal(c.uvCategory(6).label,"High");assert.equal(c.uvCategory(8).label,"Very high");assert.equal(c.uvCategory(11).label,"Extreme");
assert.equal(c.nearest([null,20,40],32),2);assert.equal(c.nearest([null,null],5),-1);
assert.equal(c.nextPrecip([{epoch:1,precipitation:9},{epoch:3,precipitation:0},{epoch:4,precipitation:0.2}],2).epoch,4);
assert.equal(c.nextPrecip([{epoch:4,precipitation:null}],2),null);
assert.equal(c.locality({locality:" Kildwick ",city:"Bradford"}),"Kildwick");assert.equal(c.locality({city:"Hamburg"}),"Hamburg");assert.equal(c.locality({}),"");
console.log("Forecast UI fixtures passed");

const week=c.weekRange([{low:-4,high:3},{low:2,high:8},{low:null,high:50},{low:9,high:2}]);
assert.equal(week.low,-4);assert.equal(week.high,8);
const range=c.dayRange({low:2,high:8},week);assert.equal(range.start,0.5);assert.equal(range.end,1);
assert.equal(c.dayRange({low:null,high:8},week),null);assert.equal(c.dayRange({low:9,high:2},week),null);
assert.equal(c.weekRange([{low:null,high:1}]),null);
const equal=c.weekRange([{low:0,high:0}]);assert.equal(c.dayRange({low:0,high:0},equal).start,0.5);
assert.equal(c.dayRange({low:-5,high:3},week),null);
console.log("Weekly temperature range fixtures passed");
