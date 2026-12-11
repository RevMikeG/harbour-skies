.pragma library
function tr(s) { return typeof qsTranslate === "function" ? qsTranslate("Weather",s) : s }
function description(code) {
    if (code === null || code === undefined) return tr("Unavailable")
    var labels = {0:tr("Clear"),1:tr("Mostly clear"),2:tr("Partly cloudy"),3:tr("Overcast"),45:tr("Fog"),48:tr("Freezing fog"),51:tr("Light drizzle"),53:tr("Drizzle"),55:tr("Heavy drizzle"),56:tr("Freezing drizzle"),57:tr("Heavy freezing drizzle"),61:tr("Light rain"),63:tr("Rain"),65:tr("Heavy rain"),66:tr("Freezing rain"),67:tr("Heavy freezing rain"),71:tr("Light snow"),73:tr("Snow"),75:tr("Heavy snow"),77:tr("Snow grains"),80:tr("Light showers"),81:tr("Rain showers"),82:tr("Heavy showers"),85:tr("Snow showers"),86:tr("Heavy snow showers"),95:tr("Thunderstorm"),96:tr("Thunderstorm with hail"),99:tr("Severe thunderstorm with hail"),100:tr("Sleet"),101:tr("Hail")}
    return labels[code] || tr("Unknown conditions")
}
function value(n,suffix) { return n === null || n === undefined || !isFinite(n) ? "—" : Math.round(n)+(suffix||"") }
function temperature(n) { return value(n,"°") }
function knownDirection(n) { return typeof n === "number" && isFinite(n) && n >= 0 && n <= 360 }
function direction(n) {
    if (!knownDirection(n)) return "—"
    return ["N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"][Math.round(((n%360+360)%360)/22.5)%16]
}
function clock(t) { return t ? t.substring(11,16) : "—" }
function dayName(t) { var p=t.split("-"); return Qt.formatDate(new Date(+p[0],+p[1]-1,+p[2],12),"dddd") }
