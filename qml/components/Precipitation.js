.pragma library

function amount(v){return typeof v==="number"&&isFinite(v)&&v>=0?v:null}

function format(v){return amount(v)===null?"—":v.toFixed(1)+" mm"}

function summary(hours){
    var count=0,total=0;
    for(var i=0;i<hours.length;i++){var v=amount(hours[i].precipitation);if(v!==null){count++;total+=v}}
    return {count:count,total:count?total:null,complete:count===hours.length&&count>0};
}

function periodDay(time){
    if(typeof time!=="string")return "";
    var t=Date.parse(time.substring(0,16)+":00Z");
    return isFinite(t)?new Date(t-3600000).toISOString().substring(0,10):"";
}

function dayHours(hours,date){return hours.filter(function(h){return periodDay(h.time)===date})}
