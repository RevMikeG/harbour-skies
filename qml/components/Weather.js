.pragma library
function description(code) {
    if (code === null || code === undefined) return "Unavailable"
    var labels = {0:"Clear",1:"Mostly clear",2:"Partly cloudy",3:"Overcast",45:"Fog",48:"Freezing fog",51:"Light drizzle",53:"Drizzle",55:"Heavy drizzle",56:"Freezing drizzle",57:"Heavy freezing drizzle",61:"Light rain",63:"Rain",65:"Heavy rain",66:"Freezing rain",67:"Heavy freezing rain",71:"Light snow",73:"Snow",75:"Heavy snow",77:"Snow grains",80:"Light showers",81:"Rain showers",82:"Heavy showers",85:"Snow showers",86:"Heavy snow showers",95:"Thunderstorm",96:"Thunderstorm with hail",99:"Severe thunderstorm with hail",100:"Sleet",101:"Hail"}
    return labels[code] || "Unknown conditions"
}
function value(n,suffix) { return n === null || n === undefined || !isFinite(n) ? "—" : Math.round(n)+(suffix||"") }
function temperature(n) { return value(n,"°") }
function direction(n) {
    if (n === null || n === undefined || !isFinite(n)) return "—"
    return ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"][Math.round(((n%360+360)%360)/22.5)%16]
}
function clock(t) { return t ? t.substring(11,16) : "—" }
function dayName(t) { var p=t.split("-"); return Qt.formatDate(new Date(+p[0],+p[1]-1,+p[2],12),"dddd") }
