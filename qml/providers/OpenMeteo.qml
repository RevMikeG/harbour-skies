import QtQuick 2.6
QtObject {
    id: provider
    property string locationName: "Kildwick"
    property real latitude: 53.91
    property real longitude: -1.99
    property bool loading: false
    property string errorMessage: ""
    property string lastUpdated: ""
    property var current: ({})
    property var hourly: []
    property var daily: []
    property var request: null
    readonly property bool available: daily.length > 0
    property Timer timeout: Timer {
        interval: 20000
        onTriggered: {
            var pending = provider.request
            provider.request = null
            if (pending) pending.abort()
            provider.loading = false
            provider.errorMessage = "Weather request timed out."
        }
    }
    function refresh() {
        if (loading) return
        loading = true
        errorMessage = ""
        var url = "https://api.open-meteo.com/v1/forecast?latitude=" + latitude
            + "&longitude=" + longitude + "&models=ukmo_seamless&timezone=auto"
            + "&wind_speed_unit=mph&forecast_days=7"
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,pressure_msl,wind_speed_10m,wind_direction_10m,wind_gusts_10m"
            + "&hourly=temperature_2m,apparent_temperature,weather_code,precipitation_probability,precipitation,visibility,wind_speed_10m,wind_gusts_10m,is_day"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,precipitation_probability_max,wind_speed_10m_max,wind_gusts_10m_max"
        var xhr = new XMLHttpRequest()
        request = xhr
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || provider.request !== xhr) return
            timeout.stop()
            provider.request = null
            loading = false
            if (xhr.status !== 200) {
                errorMessage = "Unable to retrieve weather (" + xhr.status + ")."
                return
            }
            try {
                var data = JSON.parse(xhr.responseText)
                if (data.error) throw new Error(data.reason)
                parseForecast(data)
                lastUpdated = Qt.formatDateTime(new Date(), "dd MMM hh:mm")
            } catch (e) { errorMessage = "Invalid forecast: " + e.message }
        }
        try { xhr.open("GET", url); timeout.start(); xhr.send() }
        catch (e) { timeout.stop(); request = null; loading = false; errorMessage = e.message }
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
                rain:field(h,"precipitation_probability",i), visibility:field(h,"visibility",i),
                wind:field(h,"wind_speed_10m",i), gusts:field(h,"wind_gusts_10m",i),
                night:field(h,"is_day",i) === 0})
        }
        for (var j=0; j<d.time.length; ++j) {
            days.push({date:d.time[j], code:field(d,"weather_code",j),
                high:field(d,"temperature_2m_max",j), low:field(d,"temperature_2m_min",j),
                rain:field(d,"precipitation_probability_max",j), sunrise:field(d,"sunrise",j),
                sunset:field(d,"sunset",j), wind:field(d,"wind_speed_10m_max",j),
                gusts:field(d,"wind_gusts_10m_max",j)})
        }
        current = data.current
        hourly = hours
        daily = days
    }
}
