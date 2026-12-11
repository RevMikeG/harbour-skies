const fs=require("fs"),vm=require("vm"),assert=require("assert");
const maps={};vm.createContext(maps);
vm.runInContext(fs.readFileSync("qml/providers/MapImages.js","utf8").replace(/^\.pragma library\s*/,""),maps);
const run="2026-12-11T00:00:00Z";
const stamp="2026121100";
const layers=["mean_sea_level_pressure","precipitation_rate","temperature_at_surface"];
const orders=maps.orders({orders:[{orderId:"o090210850547",name:"Europe"},{orderId:"o085956344032",name:"UK"}]});
assert.equal(orders.length,2);
assert.equal(orders[1].name,"UK");
function make(hours) {
    return {orderDetails:{files:layers.flatMap(layer=>hours.flatMap(hour=>[
        {fileId:layer+"_ts"+hour+"_+00",runDateTime:run,run:"00"},
        {fileId:layer+"_ts"+hour+"_"+stamp,runDateTime:run,run:"00"}
    ]))}};
}
const hourly=Array.from({length:55},(_,i)=>i).concat(Array.from({length:30},(_,i)=>57+i*3),[150,156,162,168]);
const coarse=Array.from({length:49},(_,i)=>i*3).concat([150,156,162,168]);
for(const [hours,count] of [[hourly,534],[coarse,318]]){
    const data=make(hours);
    assert.equal(data.orderDetails.files.length,count);
    const result=maps.catalogue(data);
    assert.equal(result.length,3);
    assert.equal(maps.catalogue(data.orderDetails)[0].frames.length,hours.length);
    assert.equal(result[0].frames.length,hours.length);
    assert.equal(result[0].frames.at(-1).hour,168);
    assert.equal(result[0].frames[0].id,"mean_sea_level_pressure_ts0_"+stamp);
    assert.equal(result[0].frames.at(-1).valid,"2026-12-18T00:00:00.000Z");
    assert.equal(result[0].frames[maps.nearest(result[0].frames,Date.parse("2026-12-11T07:30:00Z"))].hour,hours===hourly?8:9);
}
const mixed=make([0,3,6]);
mixed.orderDetails.files.push({fileId:"temperature_at_surface_ts0_2026121012",runDateTime:"2026-12-10T12:00:00Z"});
mixed.orderDetails.files.push({fileId:"temperature_at_surface_ts9_2026121112",runDateTime:run});
assert.equal(maps.catalogue(mixed).find(x=>x.id==="temperature_at_surface").frames.length,3);
assert.equal(maps.orders({orders:[{orderId:"../x"}]}).length,0);
assert.throws(()=>maps.catalogue({}));
console.log("Map Images catalogue fixtures passed");
