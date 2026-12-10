.pragma library

function uvCategory(n){if(typeof n!=="number"||!isFinite(n)||n<0)return null;var v=Math.round(n);return v<3?{label:"Low",color:"#4caf50"}:v<6?{label:"Moderate",color:"#e4be3d"}:v<8?{label:"High",color:"#f09530"}:v<11?{label:"Very high",color:"#df4848"}:{label:"Extreme",color:"#a963ce"}}

function nextPrecip(hours,now){for(var i=0;i<hours.length;i++){var h=hours[i];if(typeof h.epoch!=="number"||h.epoch<now||typeof h.precipitation!=="number"||!isFinite(h.precipitation)||h.precipitation<0.1)continue;return h}return null}

function nearest(xs,x){var best=-1,d=Infinity;for(var i=0;i<xs.length;i++){if(typeof xs[i]!=="number"||!isFinite(xs[i]))continue;var dx=Math.abs(xs[i]-x);if(dx<d){d=dx;best=i}}return best}

function locality(data){if(!data||typeof data!=="object")return "";var v=data.locality||data.city||data.principalSubdivision;return typeof v==="string"?v.trim().slice(0,100):""}
