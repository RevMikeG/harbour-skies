import QtQuick 2.6
import "Warnings.js" as NSWWS
import "WarningAlerts.js" as Alerts
import Nemo.Notifications 1.0
QtObject {
    id: service
    property var weather
    property string apiKey:""
    property bool enabled:false
    property bool ready:false
    property bool notificationsEnabled:false
    property bool allLocations:true
    property string minimumLevel:"YELLOW"
    property var alertLedger:({})
    property string alertError:""
    property real retryAfter:0
    property real lastAlertAt:0
    signal openWarnings()
    property Notification warningNotification: Notification {
        appName:"Skies"
        appIcon:"/usr/share/icons/hicolor/172x172/apps/harbour-skies.png"
        expireTimeout:-1
        maxContentLines:4
        onClicked:service.openWarnings()
    }
    property Notification exampleNotification: Notification {
        appName:"Skies"
        appIcon:"/usr/share/icons/hicolor/172x172/apps/harbour-skies.png"
        summary:"Skies test notification"
        body:"Notification test only — this is not a weather warning."
        previewSummary:summary
        previewBody:body
        urgency:Notification.Normal
        expireTimeout:-1
    }
    property bool loading:false
    property string errorMessage:""
    property real checkedAt:0
    property real now:Date.now()
    property string issuedLink:""
    property var items:[]
    property var request:null
    readonly property bool configured:enabled && apiKey.length>0
    readonly property bool fresh:configured && checkedAt>0 && now-checkedAt<(Qt.application.state===Qt.ApplicationActive?180000:420000) && errorMessage===""
    readonly property var localWarnings:configured?NSWWS.matching(items,weather.longitude,weather.latitude,now):[]
    readonly property string stateText:!configured?"Set up UK weather warnings":errorMessage!==""?"Warning check unavailable":!fresh?(loading?"Checking UK warnings…":"Warnings not recently checked"):localWarnings.length?localWarnings.length+" UK warning"+(localWarnings.length===1?"":"s")+" for this location":"No matching UK warnings"
    property Timer timeout:Timer {
        interval:20000
        onTriggered:{service.cancel();service.errorMessage="Warning request timed out."}
    }
    property Timer polling:Timer {
        interval:Qt.application.state===Qt.ApplicationActive?60000:300000;repeat:true
        running:service.configured && (Qt.application.state===Qt.ApplicationActive || service.notificationsEnabled)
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
        var n=weather.get("warningNotificationSettings")
        if(n){notificationsEnabled=n.enabled===true;allLocations=n.allLocations!==false;minimumLevel=["YELLOW","AMBER","RED"].indexOf(n.minimumLevel)>=0?n.minimumLevel:"YELLOW"}
        alertLedger=weather.get("warningAlertLedger")||({})
        ready=true
        if(configured)refresh()
    }
    function configure(key,on){
        cancel();apiKey=key.trim();enabled=on;items=[];issuedLink="";checkedAt=0;retryAfter=0;errorMessage=""
        if(!weather.put("warningSettings",{apiKey:apiKey,enabled:enabled}))errorMessage="Unable to save warning settings."
        if(configured)refresh()
    }
    function configureAlerts(on,all,min){
        notificationsEnabled=on;allLocations=all;minimumLevel=min
        alertError=""
        if(!weather.put("warningNotificationSettings",{enabled:on,allLocations:all,minimumLevel:min}))alertError="Unable to save notification settings."
        if(!on && warningNotification.replacesId)warningNotification.close()
        if(on&&configured)refresh()
    }
    function testNotification(){
        exampleNotification.replacesId=0
        exampleNotification.publish()
    }
    function notifyFresh(){
        if(!notificationsEnabled||!configured||!fresh)return
        var places=allLocations?weather.locations:[weather.place]
        var result=Alerts.plan(items,places,alertLedger,minimumLevel,now,NSWWS.matching)
        if(!result.pending.length){
            // Keep the ledger bounded as warnings expire.
            if(Object.keys(result.ledger).length!==Object.keys(alertLedger).length){
                alertLedger=result.ledger
                weather.put("warningAlertLedger",alertLedger)
            }
            return
        }
        var first=result.pending[0],w=first.warning
        var headline=w.level+" weather warning · "+w.types
        var lines=[]
        for(var i=0;i<Math.min(3,result.pending.length);i++){
            var g=result.pending[i]
            lines.push(g.warning.level+" · "+g.warning.types+" — "+g.places.join(", "))
        }
        if(result.pending.length>3)lines.push("+"+(result.pending.length-3)+" more warning updates")
        lines.push("Open Skies for official details.")
        warningNotification.summary=headline
        warningNotification.body=lines.join("\n")
        warningNotification.previewSummary=headline
        warningNotification.previewBody=first.places.join(", ")
        warningNotification.urgency=w.level==="RED"?Notification.Critical:Notification.Normal
        warningNotification.replacesId=0
        warningNotification.publish()
        alertLedger=result.ledger
        lastAlertAt=now
        if(!weather.put("warningAlertLedger",alertLedger))alertError="Unable to persist alert history; alerts may repeat after restart."
        else alertError=""
    }
    function cancel(){
        timeout.stop();var old=request;request=null
        if(old)old.abort()
        loading=false
    }
    function failed(msg){loading=false;errorMessage=msg;now=Date.now();retryAfter=Math.max(retryAfter,now+120000)}
    function fetch(url,callback){
        var xhr=new XMLHttpRequest();request=xhr
        xhr.onreadystatechange=function(){
            if(xhr.readyState!==XMLHttpRequest.DONE||service.request!==xhr)return
            timeout.stop();request=null
            if(xhr.status!==200){if(xhr.status===429)retryAfter=Date.now()+900000;failed(xhr.status===401||xhr.status===403?"Warnings key rejected. Check your separate NSWWS subscription.":xhr.status===429?"Warnings API quota reached.":"Warning request failed ("+xhr.status+").");return}
            try{callback(xhr.responseText)}catch(e){failed("Unable to read official warnings: "+e.message)}
        }
        try{xhr.open("GET",url);xhr.setRequestHeader("apikey",apiKey);timeout.start();xhr.send()}
        catch(e){cancel();failed("Unable to send warning request.")}
    }
    function success(){now=Date.now();checkedAt=now;errorMessage="";loading=false;retryAfter=0;try{notifyFresh()}catch(e){alertError="Unable to publish notification."}}
    function refresh(){
        now=Date.now()
        if(!configured||loading||now<retryAfter)return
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
