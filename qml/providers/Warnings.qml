import QtQuick 2.6
import "Warnings.js" as NSWWS
QtObject {
    id: service
    property var weather
    property string apiKey:""
    property bool enabled:false
    property bool ready:false
    property bool loading:false
    property string errorMessage:""
    property real checkedAt:0
    property real now:Date.now()
    property string issuedLink:""
    property var items:[]
    property var request:null
    readonly property bool configured:enabled && apiKey.length>0
    readonly property bool fresh:configured && checkedAt>0 && now-checkedAt<180000 && errorMessage===""
    readonly property var localWarnings:configured?NSWWS.matching(items,weather.longitude,weather.latitude,now):[]
    readonly property string stateText:!configured?"Set up UK weather warnings":errorMessage!==""?"Warning check unavailable":!fresh?(loading?"Checking UK warnings…":"Warnings not recently checked"):localWarnings.length?localWarnings.length+" UK warning"+(localWarnings.length===1?"":"s")+" for this location":"No matching UK warnings"
    property Timer timeout:Timer {
        interval:20000
        onTriggered:{service.cancel();service.errorMessage="Warning request timed out."}
    }
    property Timer polling:Timer {
        interval:60000;repeat:true
        running:service.configured && Qt.application.state===Qt.ApplicationActive
        onTriggered:service.refresh()
    }
    property Timer clock:Timer {interval:30000;repeat:true;running:service.configured;onTriggered:service.now=Date.now()}
    property Connections appState:Connections {
        target:Qt.application
        onStateChanged:if(Qt.application.state===Qt.ApplicationActive&&service.ready&&service.configured)service.refresh()
    }
    function init(){
        var s=weather.get("warningSettings")
        if(s){apiKey=s.apiKey||"";enabled=s.enabled===true}
        ready=true
        if(configured)refresh()
    }
    function configure(key,on){
        cancel();apiKey=key.trim();enabled=on;items=[];issuedLink="";checkedAt=0;errorMessage=""
        if(!weather.put("warningSettings",{apiKey:apiKey,enabled:enabled}))errorMessage="Unable to save warning settings."
        if(configured)refresh()
    }
    function cancel(){
        timeout.stop();var old=request;request=null
        if(old)old.abort()
        loading=false
    }
    function failed(msg){loading=false;errorMessage=msg;now=Date.now()}
    function fetch(url,callback){
        var xhr=new XMLHttpRequest();request=xhr
        xhr.onreadystatechange=function(){
            if(xhr.readyState!==XMLHttpRequest.DONE||service.request!==xhr)return
            timeout.stop();request=null
            if(xhr.status!==200){failed(xhr.status===401||xhr.status===403?"Warnings key rejected. Check your separate NSWWS subscription.":xhr.status===429?"Warnings API quota reached.":"Warning request failed ("+xhr.status+").");return}
            try{callback(xhr.responseText)}catch(e){failed("Unable to read official warnings: "+e.message)}
        }
        try{xhr.open("GET",url);xhr.setRequestHeader("apikey",apiKey);timeout.start();xhr.send()}
        catch(e){cancel();failed("Unable to send warning request.")}
    }
    function success(){now=Date.now();checkedAt=now;errorMessage="";loading=false}
    function refresh(){
        now=Date.now()
        if(!configured||loading)return
        loading=true
        fetch("https://data.hub.api.metoffice.gov.uk/nswws/v1.1/objects/feed",function(xml){
            var link=NSWWS.issuedUrl(xml)
            if(link===issuedLink&&checkedAt>0){success();return}
            fetch(link,function(body){
                var parsed=NSWWS.parseCollection(JSON.parse(body))
                items=parsed;issuedLink=link;success()
            })
        })
    }
    function dateTime(ms){return Qt.formatDateTime(new Date(ms),"ddd d MMM, hh:mm")+" (device time)"}
    function colour(level){return level==="RED"?"#D32F2F":level==="AMBER"?"#E89422":"#EBCB38"}
}
