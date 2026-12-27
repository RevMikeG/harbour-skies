import QtQuick 2.6
import "SecretRetry.js" as Retry
import QtQuick.LocalStorage 2.0
import "MetOffice.js" as Met
import "ForecastModels.js" as Models
import "Solar.js" as Solar
import "../components/Weather.js" as Weather

QtObject {
    id: provider
    property var locations: [{name:"Kildwick",latitude:53.91,longitude:-1.99,timezone:"Europe/London"}]
    property int selected: 0
    readonly property var place: locations[selected] || locations[0]
    readonly property string locationName: place.name
    readonly property real latitude: place.latitude
    readonly property real longitude: place.longitude
    property string source: "openmeteo"
    property string apiKey: ""
    property bool keyBusy:false
    property bool keyStored:false
    property string legacyKey:""
    property string keyError:""
    property bool keyRecoveryPending:false
    property bool keyEditing:false
    property int keyFailures:0
    property bool keyInteractiveUsed:false
    property Timer keyRetry: Timer {
        repeat:false
        onTriggered:provider.recoverKey(Retry.automaticUnlock(provider.keyFailures,provider.keyInteractiveUsed))
    }
    function recoverKey(interactive) {
        if(!Retry.canRead(keyStored,keyBusy,keyEditing,Qt.application.state===Qt.ApplicationActive,keyFailures,interactive))return
        keyRetry.stop()
        if(interactive)keyInteractiveUsed=true
        keyBusy=true
        skiesPlatform.readKey("forecast",interactive)
    }
    function scheduleKeyRecovery() {
        keyRetry.stop()
        var delay=Retry.delay(keyFailures)
        if(keyRecoveryPending&&delay>0&&Retry.canRead(keyStored,keyBusy,keyEditing,Qt.application.state===Qt.ApplicationActive,keyFailures,false)){
            keyRetry.interval=delay
            keyRetry.start()
        }
    }
    function beginKeyEdit() { keyEditing=true;keyRetry.stop() }
    function endKeyEdit() { keyEditing=false;scheduleKeyRecovery() }
    property bool ready:false
    property real retryAfter:0
    readonly property string locationZone: place && place.timezone ? place.timezone : "UTC"
    property Connections keyEvents: Connections {
        target:skiesPlatform
        onKeyStored:if(slot==="forecast"){
            provider.keyBusy=false
            if(ok){
                provider.keyStored=true;provider.legacyKey="";provider.keyError=""
                provider.save()
            }else provider.keyError=qsTr("Secure storage failed. Existing legacy key retained if present; new key is session-only.")
            provider.refresh()
        }
        onKeyRead:if(slot==="forecast"){
            provider.keyBusy=false
            if(ok){
                provider.apiKey=value;provider.keyError="";provider.keyRecoveryPending=false;provider.keyFailures=0;provider.keyRetry.stop()
                provider.retryAfter=0;provider.refresh()
            }else{
                provider.keyRecoveryPending=true;provider.keyFailures=Math.min(6,provider.keyFailures+1)
                provider.keyError=qsTr("Stored key temporarily unavailable. Retry unlock in settings if needed.")
                if(provider.source==="metoffice"&&provider.available)provider.cached=true;else if(provider.source==="openmeteo")provider.refresh()
                provider.scheduleKeyRecovery()
            }
        }
    }
    property Connections foreground:Connections {
        target:Qt.application
        onStateChanged:{
            if(Qt.application.state!==Qt.ApplicationActive){provider.keyRetry.stop();return}
            if(!provider.ready)return
            if(provider.keyRecoveryPending)provider.scheduleKeyRecovery()
            if(provider.autoRefresh&&Date.now()-provider.savedAt>=1800000)provider.refresh()
        }
    }
    property string temperatureUnit: "C"
    property string windUnit: "mph"
    property string distanceUnit: "mi"
    property bool autoRefresh: true
    property bool loading: false
    property string errorMessage: ""
    property string lastUpdated: ""
    property string zone: ""
    property bool cached: false
    property real savedAt: 0
    property var current: ({})
    property var hourly: []
    property var daily: []
    property var request: null
    readonly property bool available: daily.length > 0
    readonly property var modelIds: Models.ids()
    readonly property var modelNames: [qsTr("Automatic (recommended)"),"UK Met Office","ECMWF IFS","DWD ICON","NOAA GFS","Météo-France","Environment Canada GEM","Japan Meteorological Agency"]
    readonly property string forecastModel: Models.normalize(place.model)
    readonly property string sourceLabel: source==="metoffice"?"Met Office DataHub":forecastModel==="best_match"?qsTr("Open-Meteo · Automatic model selection"):qsTr("%1 via Open-Meteo").arg(modelNames[modelIds.indexOf(forecastModel)])
    property Timer timeout: Timer {
        interval: 25000
        onTriggered: { provider.cancel(); provider.fail(qsTr("Weather request timed out.")) }
    }
    property Timer automatic: Timer {
        interval: 3600000
        repeat: true
        running: provider.autoRefresh && Qt.application.state===Qt.ApplicationActive
        onTriggered: provider.refresh()
    }
    function db() {
        return LocalStorage.openDatabaseSync("SkiesPrivate","1.0","Local forecast and settings",2000000)
    }
    function get(key) {
        try { var result=null; db().transaction(function(tx) {
            tx.executeSql("CREATE TABLE IF NOT EXISTS kv (k TEXT PRIMARY KEY,v TEXT)")
            var r=tx.executeSql("SELECT v FROM kv WHERE k=?",[key])
            if(r.rows.length) result=JSON.parse(r.rows.item(0).v)
        }); return result } catch(e) { return null }
    }
    function put(key,val) {
        try { db().transaction(function(tx) {
            tx.executeSql("CREATE TABLE IF NOT EXISTS kv (k TEXT PRIMARY KEY,v TEXT)")
            tx.executeSql("PRAGMA secure_delete=ON")
            tx.executeSql("INSERT OR REPLACE INTO kv (k,v) VALUES (?,?)",[key,JSON.stringify(val)])
        }); return true } catch(e) { return false }
    }
    function save() {
        if(!put("settings",{locations:locations,selected:selected,source:source,apiKey:legacyKey,keyStored:keyStored,temperatureUnit:temperatureUnit,windUnit:windUnit,distanceUnit:distanceUnit,autoRefresh:autoRefresh}))
            errorMessage=qsTr("Unable to save local settings.")
    }
    function init() {
        var s=get("settings")
        if(s) {
            if(s.locations && s.locations.length) locations=s.locations
            selected=Math.max(0,Math.min(locations.length-1,s.selected||0))
            source=s.source==="metoffice"?"metoffice":"openmeteo"
            legacyKey=s.apiKey||"";apiKey=legacyKey;keyStored=s.keyStored===true
            locations=locations.map(function(p){if(!p.timezone&&p.name==="Kildwick"&&Math.abs(p.latitude-53.91)<0.001&&Math.abs(p.longitude+1.99)<0.001)p.timezone="Europe/London";return Models.withModel(p,p.model)})
            temperatureUnit=s.temperatureUnit==="F"?"F":"C"
            windUnit=s.windUnit||"mph"; distanceUnit=s.distanceUnit||"mi"
            autoRefresh=s.autoRefresh!==false
        }
        ready=true;restore()
        if(legacyKey){keyBusy=true;skiesPlatform.storeKey("forecast",legacyKey)}
        else if(keyStored){keyRecoveryPending=true;scheduleKeyRecovery()}
        else refresh()
    }
    function key() { return Models.cacheKey(source,latitude,longitude,forecastModel) }
    function cancel() {
        timeout.stop()
        var pending=request; request=null
        if(pending) pending.abort()
        loading=false
    }
    function restore() {
        current=({}); hourly=[]; daily=[]; lastUpdated=""; zone=""; cached=false
        var c=get(key())
        if(c && c.data && Date.now()-c.savedAt<86400000) {
            assign(c.data,c.savedAt,true)
        }
    }
    function assign(data,stamp,fromCache) {
        current=data.current
        if(source==="metoffice"){
            var c={};for(var k in current)c[k]=current[k]
            var currentMs=Date.parse(c.time+":00Z")
            if(isFinite(currentMs))c.displayTime=skiesPlatform.localIso(currentMs,locationZone)
            current=c
        }
        hourly=data.hourly.filter(function(h){return !isFinite(h.epoch)||h.epoch>=Date.now()}).map(function(h){
            if(source!=="metoffice")return h
            var c={};for(var k in h)c[k]=h[k]
            c.displayTime=skiesPlatform.localIso(h.epoch,locationZone)
            return c
        })
        // Keep the retrieved daily periods; stale forecasts are explicitly labelled.
        daily=data.daily.map(function(d){
            if(source!=="metoffice")return d
            var copy={}
            for(var k in d)copy[k]=d[k]
            var sun=Solar.solarTimes(d.date,latitude,longitude)
            copy.sunrise=sun.sunrise;copy.sunset=sun.sunset;copy.solarStatus=sun.solarStatus
            return copy
        }); zone=source==="metoffice"?locationZone:(data.zone||"")
        savedAt=stamp
        lastUpdated=Qt.formatDateTime(new Date(stamp),"dd MMM hh:mm")
        cached=fromCache
    }
    function complete(data) {
        var stamp=Date.now()
        assign(data,stamp,false)
        put(key(),{data:data,savedAt:stamp})
        loading=false;retryAfter=0
    }
    function choose(index) {
        if(index<0 || index>=locations.length) return
        cancel(); selected=index; errorMessage=""; save(); restore(); refresh()
    }
    function add(name,lat,lon,timezone) {
        if(!isFinite(lat)||!isFinite(lon)||lat< -90||lat>90||lon< -180||lon>180) return
        for(var i=0;i<locations.length;i++) {
            if(Math.abs(locations[i].latitude-lat)<0.0001 && Math.abs(locations[i].longitude-lon)<0.0001) {
                if(locations[i].name==="Current location"&&name!=="Current location"){
                    var updated=locations.slice();updated[i]=Models.withModel({name:name,latitude:locations[i].latitude,longitude:locations[i].longitude,timezone:timezone&&timezone!=="UTC"?timezone:locations[i].timezone||"UTC"},locations[i].model);locations=updated
                }
                choose(i);return
            }
        }
        if(locations.length>=20) {errorMessage=qsTr("Maximum 20 saved locations.");return}
        locations=locations.concat([{name:name,latitude:lat,longitude:lon,timezone:timezone||"UTC",model:"best_match"}]); choose(locations.length-1)
    }
    function remove(index) {
        if(locations.length<=1 || index<0 || index>=locations.length) return
        var list=locations.slice(); list.splice(index,1)
        cancel(); locations=list; selected=Math.max(0,Math.min(selected-(index<selected?1:0),list.length-1))
        choose(selected)
    }
    function configure(newSource,newKey,temp,wind,dist,automaticRefresh,timezone,model) {
        if(keyBusy)return
        cancel();retryAfter=0;source=newSource;temperatureUnit=temp;windUnit=wind;distanceUnit=dist;autoRefresh=automaticRefresh
        var list=locations.slice(),old=list[selected]
        list[selected]=Models.withModel(old,model===undefined?old.model:model)
        list[selected].timezone=skiesPlatform.validZone(timezone)?timezone:"UTC"
        locations=list
        var next=newKey.trim()
        // An empty editor while an existing key is locked is not a deletion.
        var preserve=keyRecoveryPending&&keyStored&&next===""
        if(preserve)next=apiKey
        var changed=!preserve&&(next!==apiKey||(!keyStored&&next!=="")||legacyKey!==""||keyError!=="")
        if(changed){keyRetry.stop();keyRecoveryPending=false;keyFailures=0}
        apiKey=next;save();restore()
        if(changed){keyBusy=true;keyError="";skiesPlatform.storeKey("forecast",next)}
        else refresh()
    }
    function temp(n) { return Weather.value(n===null||n===undefined?null:temperatureUnit==="F"?n*1.8+32:n,"°"+temperatureUnit) }
    function wind(n) { return Weather.value(n===null||n===undefined?null:windUnit==="km/h"?n*1.609344:windUnit==="m/s"?n/2.236936292:n," "+windUnit) }
    function distance(n) { return Weather.value(n===null||n===undefined?null:n/(distanceUnit==="mi"?1609.344:1000)," "+distanceUnit) }
    function sunTime(day,event) {
        if(!day)return "—"
        var t=day[event]
        if(t) {
            var clock=Weather.clock(t)
            if(source!=="metoffice")return clock
            var ms=Date.parse(t+":00Z")
            var local=skiesPlatform.localIso(ms,locationZone)
            return Weather.clock(local)+(local.substring(0,10)!==day.date?" ("+local.substring(8,10)+"/"+local.substring(5,7)+")":"")
        }
        if(day.solarStatus==="polar-day")return qsTr("Sun stays above horizon")
        if(day.solarStatus==="polar-night")return qsTr("Sun stays below horizon")
        return "—"
    }
    function fail(message) { loading=false; errorMessage=message; if(available) cached=true; retryAfter=Math.max(retryAfter,Date.now()+120000) }
    function fetch(url,auth,callback) {
        var xhr=new XMLHttpRequest(); request=xhr
        xhr.onreadystatechange=function() {
            if(xhr.readyState!==XMLHttpRequest.DONE || provider.request!==xhr) return
            timeout.stop(); request=null
            if(xhr.status!==200) {
                if(xhr.status===429)retryAfter=Date.now()+900000
                fail(xhr.status===401||xhr.status===403?qsTr("API key rejected. Check your Global Spot subscription."):xhr.status===429?qsTr("Weather API quota reached."):qsTr("Weather request failed (")+xhr.status+").")
                return
            }
            try { var data=JSON.parse(xhr.responseText); if(data.error) throw new Error("Provider error"); callback(data) }
            catch(e) { fail(qsTr("Unable to interpret forecast. ")+e.message) }
        }
        try {
            xhr.open("GET",url)
            if(auth) { xhr.setRequestHeader("apikey",apiKey); xhr.setRequestHeader("Accept","application/json") }
            timeout.start(); xhr.send()
        } catch(e) { cancel(); fail(qsTr("Unable to send weather request.")) }
    }
    function refresh() {
        if(loading||keyBusy||Date.now()<retryAfter) return
        errorMessage=""
        if(available && Date.now()-savedAt>3600000) cached=true
        if(source==="metoffice" && !apiKey && keyRecoveryPending)return
        if(source==="metoffice" && !apiKey) {fail(qsTr("Enter your Met Office Global Spot API key in Settings."));return}
        loading=true
        var coords="latitude="+latitude.toFixed(4)+"&longitude="+longitude.toFixed(4)
        if(source==="metoffice") {
            var base="https://data.hub.api.metoffice.gov.uk/sitespecific/v0/point/"
            var q="?"+coords+"&excludeParameterMetadata=true&includeLocationName=true"
            fetch(base+"hourly"+q,true,function(h) {
                fetch(base+"daily"+q,true,function(d) { complete(Met.parse(h,d,Date.now())) })
            })
        } else {
            var url="https://api.open-meteo.com/v1/forecast?"+coords
                +"&models="+encodeURIComponent(forecastModel)+"&timezone=auto&wind_speed_unit=mph&forecast_days=7"
                +"&current=temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,pressure_msl,wind_speed_10m,wind_direction_10m,wind_gusts_10m"
                +"&hourly=temperature_2m,apparent_temperature,weather_code,precipitation_probability,precipitation,visibility,wind_speed_10m,wind_direction_10m,wind_gusts_10m,is_day"
                +"&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,precipitation_probability_max,precipitation_sum,wind_speed_10m_max,wind_direction_10m_dominant,wind_gusts_10m_max"
            fetch(url,false,function(data){ complete(parseForecast(data)) })
        }
    }
    function field(section, key, index) {
        return section[key] && index < section[key].length ? section[key][index] : null
    }
    function parseForecast(data) {
        var h = data.hourly, d = data.daily, hours = [], days = []
        if (!data.current || !h || !d || !h.time || !d.time || !d.time.length)
            throw new Error("Incomplete forecast")
        for (var i=0; i<h.time.length; ++i) {
            if (h.time[i] < data.current.time) continue
            hours.push({time:h.time[i], temperature:field(h,"temperature_2m",i),
                feelsLike:field(h,"apparent_temperature",i), code:field(h,"weather_code",i),
                rain:field(h,"precipitation_probability",i), precipitation:field(h,"precipitation",i), visibility:field(h,"visibility",i),
                wind:field(h,"wind_speed_10m",i), windDirection:field(h,"wind_direction_10m",i), gusts:field(h,"wind_gusts_10m",i),
                night:field(h,"is_day",i) === 0})
        }
        for (var j=0; j<d.time.length; ++j) {
            days.push({date:d.time[j], code:field(d,"weather_code",j),
                high:field(d,"temperature_2m_max",j), low:field(d,"temperature_2m_min",j),
                rain:field(d,"precipitation_probability_max",j), precipitation:field(d,"precipitation_sum",j), sunrise:field(d,"sunrise",j),
                sunset:field(d,"sunset",j), wind:field(d,"wind_speed_10m_max",j),
                windDirection:field(d,"wind_direction_10m_dominant",j), gusts:field(d,"wind_gusts_10m_max",j)})
        }
        var offset=data.utc_offset_seconds || 0
        for(var k=0;k<hours.length;k++) hours[k].epoch=Date.parse(hours[k].time+":00Z")-offset*1000
        data.current.visibility=hours.length?hours[0].visibility:null
        return {current:data.current,hourly:hours,daily:days,zone:data.timezone_abbreviation || data.timezone || qsTr("Location time")}
    }
}
