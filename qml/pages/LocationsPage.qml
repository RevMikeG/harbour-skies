import QtQuick 2.6
import Sailfish.Silica 1.0
import QtPositioning 5.2
import "../components/ForecastUI.js" as UI
Page {
    id: page
    property var weather
    property var results: []
    property var request: null
    property bool searching: false
    property string message: ""
    property bool resolving:false
    property var fix:null
    function stopSearch() {
        timer.stop(); var old=request; request=null
        if(old) old.abort()
        searching=false
    }
    function finishFix(name,zone){var p=fix;fix=null;resolving=false;if(!p)return;weather.add(name||"Current location",p.latitude,p.longitude,zone||"UTC");pageStack.pop()}
    function resolveFix(lat,lon){
        fix={latitude:lat,longitude:lon}
        if(!nameLocation.checked){finishFix("Current location","UTC");return}
        resolving=true;message=qsTr("Finding nearby place…")
        var xhr=new XMLHttpRequest();request=xhr
        xhr.onreadystatechange=function(){
            if(xhr.readyState!==XMLHttpRequest.DONE||page.request!==xhr)return
            reverseTimer.stop();request=null
            try{if(xhr.status!==200)throw Error("Lookup unavailable");var d=JSON.parse(xhr.responseText);finishFix(UI.locality(d)||"Current location",d.countryCode==="GB"?"Europe/London":"UTC")}
            catch(e){finishFix("Current location","UTC")}
        }
        try{xhr.open("GET","https://api.bigdatacloud.net/data/reverse-geocode-client?latitude="+lat.toFixed(4)+"&longitude="+lon.toFixed(4)+"&localityLanguage=en");reverseTimer.start();xhr.send()}
        catch(e){reverseTimer.stop();request=null;finishFix("Current location","UTC")}
    }
    Timer {id:reverseTimer;interval:12000;onTriggered:{var old=page.request;page.request=null;if(old)old.abort();page.finishFix("Current location","UTC")}}
    Timer { id:timer; interval:15000; onTriggered:{page.stopSearch();page.message=qsTr("Search timed out.")} }
    function search() {
        if(resolving||gps.active)return
        stopSearch(); results=[]; message=""
        var q=query.text.trim()
        if(q.length<2) {message=qsTr("Enter a town or UK postcode.");return}
        var postcode=/^[A-Z]{1,2}[0-9][A-Z0-9]?\s*[0-9][A-Z]{2}$/i.test(q)
        var url=postcode?"https://api.postcodes.io/postcodes/"+encodeURIComponent(q):
            "https://geocoding-api.open-meteo.com/v1/search?name="+encodeURIComponent(q)+"&count=15&language=en&format=json"
        var xhr=new XMLHttpRequest(); request=xhr; searching=true
        xhr.onreadystatechange=function() {
            if(xhr.readyState!==XMLHttpRequest.DONE||page.request!==xhr)return
            timer.stop(); request=null; searching=false
            try {
                if(xhr.status!==200) throw new Error("Search failed")
                var d=JSON.parse(xhr.responseText), list=[]
                if(postcode && d.result) list.push({name:d.result.postcode,detail:d.result.admin_district||"",latitude:d.result.latitude,longitude:d.result.longitude,timezone:"Europe/London"})
                else if(d.results) for(var i=0;i<d.results.length;i++) {
                    var r=d.results[i]; list.push({name:r.name,detail:[r.admin1,r.country].filter(function(v){return !!v}).join(", "),latitude:r.latitude,longitude:r.longitude,timezone:r.timezone||"UTC"})
                }
                results=list; if(!list.length)message=qsTr("No matching locations.")
            } catch(e) {message=qsTr("Unable to find location. Check your connection or postcode.")}
        }
        try {xhr.open("GET",url);timer.start();xhr.send()} catch(e){stopSearch();message=qsTr("Search failed.")}
    }
    PositionSource {
        id: gps
        active:false
        updateInterval:1000
        onPositionChanged: {
            if(!gps.active || !position.latitudeValid || !position.longitudeValid)return
            var c=position.coordinate
            gps.stop(); gpsTimer.stop()
            page.resolveFix(c.latitude,c.longitude)
        }
    }
    Timer { id:gpsTimer; interval:45000; onTriggered:{gps.stop();page.message=qsTr("No GPS fix. Check location permissions and try outside.")} }
    Component.onDestruction: {reverseTimer.stop();stopSearch();gps.stop()}
    SilicaFlickable {
        anchors.fill:parent
        contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content; width:parent.width; spacing:Theme.paddingSmall
            PageHeader {title: qsTr("Locations")}
            SectionHeader {text: qsTr("Saved locations")}
            Repeater {
                model:weather.locations
                delegate:ListItem {
                    width:parent.width
                    contentHeight:Theme.itemSizeMedium
                    Label {x:Theme.horizontalPageMargin; anchors.verticalCenter:parent.verticalCenter; width:parent.width-2*x; truncationMode:TruncationMode.Fade; text:modelData.name+(index===weather.selected?"  •":"")}
                    onClicked: {weather.choose(index);pageStack.pop()}
                    menu: ContextMenu {MenuItem{text: qsTr("Remove"); enabled:weather.locations.length>1; onClicked:weather.remove(index)}}
                }
            }
            TextSwitch {id:nameLocation;text: qsTr("Find nearby place name");checked:false;enabled:!gps.active&&!resolving;description:qsTr("Optional: send this GPS fix (rounded to four decimals) to BigDataCloud to identify the locality. No background lookups.")}
            Button {anchors.horizontalCenter:parent.horizontalCenter; text:resolving?qsTr("Finding place…"):gps.active?qsTr("Locating…"):qsTr("Use GPS location"); enabled:!gps.active&&!resolving&&!searching; onClicked:{message="";gps.start();gpsTimer.start()}}
            SectionHeader {text: qsTr("Add a location")}
            SearchField {id:query; width:parent.width; placeholderText: qsTr("Town, village or UK postcode"); EnterKey.onClicked:page.search()}
            Button {anchors.horizontalCenter:parent.horizontalCenter; text: qsTr("Search"); enabled:!searching&&!resolving&&!gps.active; onClicked:page.search()}
            BusyIndicator {anchors.horizontalCenter:parent.horizontalCenter; running:searching; visible:running; size:BusyIndicatorSize.Medium}
            Label {x:Theme.horizontalPageMargin; width:parent.width-2*x; visible:message!==""&&message!==qsTr("No matching locations."); text:message; wrapMode:Text.WordWrap; color:Theme.secondaryColor}
            ViewPlaceholder {
                width:parent.width;height:enabled?Theme.itemSizeHuge*2:0
                enabled:!searching&&results.length===0&&message===qsTr("No matching locations.")
                text:qsTr("No matching locations.")
            }
            Repeater {
                model:results
                delegate:BackgroundItem {
                    width:parent.width; height:Theme.itemSizeMedium
                    Column {
                        anchors.verticalCenter:parent.verticalCenter; x:Theme.horizontalPageMargin; width:parent.width-2*x
                        Label {width:parent.width;text:modelData.name;truncationMode:TruncationMode.Fade}
                        Label {width:parent.width;text:modelData.detail;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;truncationMode:TruncationMode.Fade}
                    }
                    onClicked:{weather.add(modelData.name,modelData.latitude,modelData.longitude,modelData.timezone);pageStack.pop()}
                }
            }
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:qsTr("Town search: Open-Meteo/GeoNames. UK postcode search: Postcodes.io. GPS coordinates are used only when you choose to locate. Optional place naming: BigDataCloud.")}
        }
        VerticalScrollDecorator {}
    }
}
