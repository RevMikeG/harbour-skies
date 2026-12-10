const fs=require("fs"),vm=require("vm"),assert=require("assert");
const c={};vm.createContext(c);vm.runInContext(fs.readFileSync("qml/components/ForecastUI.js","utf8").replace(/^\.pragma library\s*/,""),c);
assert.equal(c.uvCategory(null),null);assert.equal(c.uvCategory(-1),null);assert.equal(c.uvCategory(0).label,"Low");assert.equal(c.uvCategory(3).label,"Moderate");assert.equal(c.uvCategory(6).label,"High");assert.equal(c.uvCategory(8).label,"Very high");assert.equal(c.uvCategory(11).label,"Extreme");
assert.equal(c.nearest([null,20,40],32),2);assert.equal(c.nearest([null,null],5),-1);
assert.equal(c.nextPrecip([{epoch:1,precipitation:9},{epoch:3,precipitation:0},{epoch:4,precipitation:0.2}],2).epoch,4);
assert.equal(c.nextPrecip([{epoch:4,precipitation:null}],2),null);
assert.equal(c.locality({locality:" Kildwick ",city:"Bradford"}),"Kildwick");assert.equal(c.locality({city:"Hamburg"}),"Hamburg");assert.equal(c.locality({}),"");
console.log("Forecast UI fixtures passed");
