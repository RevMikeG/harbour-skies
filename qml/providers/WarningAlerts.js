.pragma library

function rank(level){return {YELLOW:1,AMBER:2,RED:3}[level]||0}

function placeKey(p){return Number(p.latitude).toFixed(4)+","+Number(p.longitude).toFixed(4)}

function warningKey(w,p){return JSON.stringify([String(w.id),placeKey(p),w.level,w.from,w.to,w.issued||"",w.headline||"",w.types||""])}

function plan(items,places,seen,minimum,now,match){
    var ledger={},pending=[],groups={},old=seen||{};
    Object.keys(old).forEach(function(k){if(typeof old[k]==="number"&&old[k]>now)ledger[k]=old[k]});
    for(var i=0;i<places.length;i++){
        var p=places[i],list=match(items,p.longitude,p.latitude,now);
        for(var j=0;j<list.length;j++){
            var w=list[j];
            if(w.to<=now||rank(w.level)<rank(minimum))continue;
            var key=warningKey(w,p);
            if(ledger[key])continue;
            ledger[key]=w.to;
            var groupKey=JSON.stringify([w.id,w.level,w.from,w.to,w.issued||"",w.headline||"",w.types||""]);
            if(!groups[groupKey]){groups[groupKey]={warning:w,places:[]};pending.push(groups[groupKey])}
            groups[groupKey].places.push(p.name);
        }
    }
    pending.sort(function(a,b){return rank(b.warning.level)-rank(a.warning.level)||a.warning.from-b.warning.from});
    return {ledger:ledger,pending:pending};
}
