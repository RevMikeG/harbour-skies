.pragma library

// Solar position using standard NOAA-style Julian century equations.
// Standard apparent horizon (-0.833 degrees); times are estimates in UTC.
function solarPosition(ms) {
    var rad=Math.PI/180, t=(ms/86400000+2440587.5-2451545)/36525;
    var l=((280.46646+t*(36000.76983+t*0.0003032))%360+360)%360;
    var m=(357.52911+t*(35999.05029-0.0001537*t))*rad;
    var e=0.016708634-t*(0.000042037+0.0000001267*t);
    var center=Math.sin(m)*(1.914602-t*(0.004817+0.000014*t))+Math.sin(2*m)*(0.019993-0.000101*t)+Math.sin(3*m)*0.000289;
    var omega=(125.04-1934.136*t)*rad;
    var lambda=(l+center-0.00569-0.00478*Math.sin(omega))*rad;
    var ob=(23+(26+(21.448-t*(46.815+t*(0.00059-t*0.001813)))/60)/60+0.00256*Math.cos(omega))*rad;
    var y=Math.pow(Math.tan(ob/2),2), lr=l*rad;
    return {declination:Math.asin(Math.sin(ob)*Math.sin(lambda)),eq:4/rad*(y*Math.sin(2*lr)-2*e*Math.sin(m)+4*e*y*Math.sin(m)*Math.cos(2*lr)-0.5*y*y*Math.sin(4*lr)-1.25*e*e*Math.sin(2*m))};
}

function solarTimes(date,lat,lon) {
    var rad=Math.PI/180, midnight=Date.parse(date+"T00:00:00Z");
    if(!isFinite(midnight)||typeof lat!=="number"||typeof lon!=="number"||!isFinite(lat)||!isFinite(lon)||Math.abs(lat)>90||Math.abs(lon)>180) return {sunrise:null,sunset:null,solarStatus:"unavailable"};
    var latitude=Math.max(-89.999999,Math.min(89.999999,lat))*rad;
    var noon=720-4*lon;
    function event(sign) {
        var minutes=noon;
        for(var i=0;i<4;i++) {
            var p=solarPosition(midnight+minutes*60000);
            var cosH=(Math.cos(90.833*rad)-Math.sin(latitude)*Math.sin(p.declination))/(Math.cos(latitude)*Math.cos(p.declination));
            if(cosH>1||cosH< -1) return {time:null,status:cosH>1?"polar-night":"polar-day"};
            minutes=noon-p.eq+sign*4*Math.acos(cosH)/rad;
        }
        return {time:new Date(midnight+Math.round(minutes)*60000).toISOString().substring(0,16),status:"normal"};
    }
    var rise=event(-1),set=event(1);
    return {sunrise:rise.time,sunset:set.time,solarStatus:rise.status===set.status?rise.status:"partial"};
}
