.pragma library

function valid(x) { return typeof x === "number" && isFinite(x) }
function scale(x,f) { return valid(x) ? x*f : null }
function code(n) {
    if (!valid(n)) return null
    var map = {0:0,1:0,2:2,3:2,5:45,6:45,7:3,8:3,9:80,10:80,11:53,12:61,13:82,14:82,15:65,16:100,17:100,18:100,19:101,20:101,21:101,22:85,23:85,24:71,25:86,26:86,27:75,28:95,29:95,30:95}
    return map[n] === undefined ? null : map[n]
}
function night(n) { return [0,2,9,13,16,19,22,25,28].indexOf(n) >= 0 }
function series(data) {
    var p = data.features && data.features[0] && data.features[0].properties
    if (!p || !p.timeSeries || !p.timeSeries.length) throw new Error("Empty Met Office forecast")
    return p.timeSeries
}
function epoch(time) {
    // Some responses omit seconds. Normalise for Qt 5's ISO date parser.
    if (typeof time !== "string") return NaN
    return Date.parse(time.replace(/T(\d\d:\d\d)Z$/, "T$1:00Z"))
}
function iso(ms) { return new Date(ms).toISOString().substring(0,16) }
function parse(hdata,ddata,now) {
    var hs=series(hdata), ds=series(ddata), hours=[], days=[], best=null, distance=Infinity
    var today=iso(now).substring(0,10)
    for(var i=0;i<hs.length;i++) {
        var h=hs[i], t=epoch(h.time)
        if (!isFinite(t)) continue
        if (Math.abs(t-now)<distance) { best=h; distance=Math.abs(t-now) }
        if(t<now) continue
        hours.push({time:iso(t),epoch:t,temperature:h.screenTemperature,feelsLike:h.feelsLikeTemperature,
            code:code(h.significantWeatherCode),rain:h.probOfPrecipitation,precipitation:valid(h.totalPrecipAmount)&&h.totalPrecipAmount>=0?h.totalPrecipAmount:null,visibility:h.visibility,
            wind:scale(h.windSpeed10m,2.236936292),windDirection:valid(h.windDirectionFrom10m)?h.windDirectionFrom10m:null,gusts:scale(h.windGustSpeed10m,2.236936292),night:night(h.significantWeatherCode)})
    }
    for(var j=0;j<ds.length;j++) {
        var d=ds[j], dt=epoch(d.time)
        if(!isFinite(dt)) continue
        var date=iso(dt).substring(0,10)
        if(date<today) continue
        var a=d.dayProbabilityOfPrecipitation, b=d.nightProbabilityOfPrecipitation
        days.push({date:date,code:code(valid(d.daySignificantWeatherCode)?d.daySignificantWeatherCode:d.nightSignificantWeatherCode),
            high:d.dayMaxScreenTemperature,low:d.nightMinScreenTemperature,
            rain:valid(a)&&valid(b)?Math.max(a,b):valid(a)?a:valid(b)?b:null,
            sunrise:null,sunset:null,wind:scale(d.midday10MWindSpeed,2.236936292),windDirection:valid(d.midday10MWindDirection)?d.midday10MWindDirection:null,gusts:scale(d.midday10MWindGust,2.236936292),windLabel:"Midday wind"})
    }
    if(!best || distance>5400000 || !hours.length || !days.length) throw new Error("Met Office forecast is incomplete or out of date")
    var c={time:iso(epoch(best.time)),temperature_2m:best.screenTemperature,apparent_temperature:best.feelsLikeTemperature,
        relative_humidity_2m:best.screenRelativeHumidity,weather_code:code(best.significantWeatherCode),
        pressure_msl:scale(best.mslp,0.01),wind_speed_10m:scale(best.windSpeed10m,2.236936292),
        wind_direction_10m:best.windDirectionFrom10m,wind_gusts_10m:scale(best.windGustSpeed10m,2.236936292),
        is_day:night(best.significantWeatherCode)?0:1,visibility:best.visibility,uv:best.uvIndex}
    return {current:c,hourly:hours,daily:days,zone:"UTC"}
}
