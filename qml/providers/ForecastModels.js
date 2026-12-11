// Supported current Open-Meteo forecast model identifiers.
// Automatic may blend multiple sources; it is not a single identified model.
function ids() {
    return ["best_match","ukmo_seamless","ecmwf_ifs","icon_seamless","gfs_seamless","meteofrance_seamless","gem_seamless","jma_seamless"]
}
function normalize(id) {
    return ids().indexOf(id)>=0 ? id : "best_match"
}
function cacheKey(source,lat,lon,model) {
    var key="forecast:"+source+":"+lat.toFixed(4)+","+lon.toFixed(4)
    return source==="openmeteo" ? key+":"+normalize(model) : key
}
function withModel(place,model) {
    var copy={}
    for(var k in place)copy[k]=place[k]
    copy.model=normalize(model)
    return copy
}
