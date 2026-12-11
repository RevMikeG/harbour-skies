.pragma library
function orders(data) {
    if (!data || !Array.isArray(data.orders)) throw Error("orders");
    return data.orders.filter(function(o) {
        return o && typeof o.orderId === "string" && /^[A-Za-z0-9_.-]{1,180}$/.test(o.orderId) && o.orderId !== "." && o.orderId !== "..";
    }).map(function(o) {
        return {id:o.orderId, name:typeof o.name==="string"&&o.name.trim()?o.name:o.orderId,
                regions:Array.isArray(o.regions)?o.regions:[]};
    });
}
function catalogue(data) {
    var root=data&&(data.orderDetails||data);
    if(!root||!Array.isArray(root.files)) throw Error("catalogue");
    var groups=Object.create(null), latest=Object.create(null);
    root.files.forEach(function(f) {
        if(!f||typeof f.fileId!=="string")return;
        var m=/^([A-Za-z0-9_-]+)_ts(\d{1,3})_(\d{10})$/.exec(f.fileId);
        if(!m)return;
        var h=Number(m[2]), stamp=m[3], date=Date.parse(f.runDateTime);
        if(h>168||!isFinite(date))return;
        var expected=new Date(date).toISOString().slice(0,13).replace(/[-T]/g,"");
        if(stamp!==expected)return;
        if(!latest[m[1]]||stamp>latest[m[1]])latest[m[1]]=stamp;
        var key=m[1]+"|"+stamp;
        if(!groups[key])groups[key]={};
        groups[key][h]={id:f.fileId,hour:h,run:f.runDateTime,valid:new Date(date+h*3600000).toISOString()};
    });
    return Object.keys(latest).sort().map(function(layer) {
        var group=groups[layer+"|"+latest[layer]];
        return {id:layer,frames:Object.keys(group).map(function(k){return group[k]}).sort(function(a,b){return a.hour-b.hour})};
    });
}
function nearest(frames, now) {
    if(!frames.length)return -1;
    for(var i=0;i<frames.length;i++)if(Date.parse(frames[i].valid)>=now)return i;
    return frames.length-1;
}
