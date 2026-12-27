import QtQuick 2.6
import "SecretRetry.js" as Retry
import "Warnings.js" as NSWWS
import "WarningAlerts.js" as Alerts
import Nemo.Notifications 1.0
QtObject {
    id: service
    property var weather
    property string apiKey:""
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
        onTriggered:service.recoverKey(Retry.automaticUnlock(service.keyFailures,service.keyInteractiveUsed))
    }
    function recoverKey(interactive) {
        if(!Retry.canRead(keyStored,keyBusy,keyEditing,Qt.application.state===Qt.ApplicationActive,keyFailures,interactive))return
        keyRetry.stop()
        if(interactive)keyInteractiveUsed=true
        keyBusy=true
        skiesPlatform.readKey("warnings",interactive)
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
    property Connections keyEvents:Connections {
        target:skiesPlatform
        onKeyStored:if(slot==="warnings"){
            service.keyBusy=false
            if(ok){service.keyStored=true;service.legacyKey="";service.keyError="";service.saveSettings()}
            else service.keyError=qsTr("Secure storage failed. Existing legacy key retained if present; new key is session-only.")
            if(service.configured)service.refresh()
        }
        onKeyRead:if(slot==="warnings"){
            service.keyBusy=false
            if(ok){
                service.apiKey=value;service.keyError="";service.keyRecoveryPending=false;service.keyFailures=0;service.keyRetry.stop()
                if(service.configured){service.retryAfter=0;service.refresh()}
            }else{
                service.keyRecoveryPending=true;service.keyFailures=Math.min(6,service.keyFailures+1)
                service.keyError=qsTr("Stored key temporarily unavailable. Retry unlock in settings if needed.")
                
                service.scheduleKeyRecovery()
            }
        }
    }
    property bool enabled:false
    property var bannerPreference:null
    readonly property bool showBanner: bannerPreference===null ? enabled : bannerPreference===true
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
        summary:qsTr("Skies test notification")
        body:qsTr("Notification test only — this is not a weather warning.")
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
    readonly property string stateText:!configured?qsTr("Set up UK weather warnings"):errorMessage!==""?qsTr("Warning check unavailable"):!fresh?(loading?qsTr("Checking UK warnings…"):qsTr("Warnings not recently checked")):localWarnings.length?(localWarnings.length===1?qsTr("%n UK warning for this location", "", localWarnings.length):qsTr("%n UK warnings for this location", "", localWarnings.length)):qsTr("No matching UK warnings")
    property Timer timeout:Timer {
        interval:20000
        onTriggered:{service.cancel();service.failed(qsTr("Warning request timed out."))}
    }
    property Timer polling:Timer {
        interval:Qt.application.state===Qt.ApplicationActive?60000:300000;repeat:true
        running:service.configured && (Qt.application.state===Qt.ApplicationActive || service.notificationsEnabled)
        onTriggered:service.refresh()
    }
    property Timer clock:Timer {interval:30000;repeat:true;running:service.configured;onTriggered:service.now=Date.now()}
    property Connections appState:Connections {
        target:Qt.application
        onStateChanged:{
            if(Qt.application.state!==Qt.ApplicationActive){service.keyRetry.stop();return}
            if(!service.ready)return
            if(service.keyRecoveryPending)service.scheduleKeyRecovery()
            if(service.configured)service.refresh()
        }
    }
    function init(){
        var s=weather.get("warningSettings")
        if(s){legacyKey=s.apiKey||"";apiKey=legacyKey;keyStored=s.keyStored===true;enabled=s.enabled===true;bannerPreference=typeof s.showBanner==="boolean"?s.showBanner:null}
        var n=weather.get("warningNotificationSettings")
        if(n){notificationsEnabled=n.enabled===true;allLocations=n.allLocations!==false;minimumLevel=["YELLOW","AMBER","RED"].indexOf(n.minimumLevel)>=0?n.minimumLevel:"YELLOW"}
        alertLedger=weather.get("warningAlertLedger")||({})
        ready=true
        if(legacyKey){keyBusy=true;skiesPlatform.storeKey("warnings",legacyKey)}
        else if(keyStored){keyRecoveryPending=true;scheduleKeyRecovery()}
        else if(configured)refresh()
    }
    function saveSettings(){
        if(!weather.put("warningSettings",{apiKey:legacyKey,keyStored:keyStored,enabled:enabled,showBanner:bannerPreference}))keyError=qsTr("Unable to save warning settings.")
    }
    function configure(key,on,show){
        if(keyBusy)return
        cancel();var next=key.trim()
        // An empty editor while an existing key is locked is not a deletion.
        var preserve=keyRecoveryPending&&keyStored&&next===""
        if(preserve)next=apiKey
        var changed=!preserve&&(next!==apiKey||(!keyStored&&next!=="")||legacyKey!==""||keyError!=="")
        if(changed){keyRetry.stop();keyRecoveryPending=false;keyFailures=0}
        apiKey=next;enabled=on;if(typeof show==="boolean")bannerPreference=show;items=[];issuedLink="";checkedAt=0;retryAfter=0;errorMessage=""
        saveSettings()
        if(changed){keyBusy=true;keyError="";skiesPlatform.storeKey("warnings",next)}
        else if(configured)refresh()
    }
    function configureAlerts(on,all,min){
        notificationsEnabled=on;allLocations=all;minimumLevel=min
        alertError=""
        if(!weather.put("warningNotificationSettings",{enabled:on,allLocations:all,minimumLevel:min}))alertError=qsTr("Unable to save notification settings.")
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
        var headline=w.level+qsTr(" weather warning · ")+w.types
        var lines=[]
        for(var i=0;i<Math.min(3,result.pending.length);i++){
            var g=result.pending[i]
            lines.push(g.warning.level+" · "+g.warning.types+" — "+g.places.join(", "))
        }
        if(result.pending.length>3)lines.push((result.pending.length===4?qsTr("+%n more warning update", "", 1):qsTr("+%n more warning updates", "", result.pending.length-3)))
        lines.push(qsTr("Open Skies for official details."))
        warningNotification.summary=headline
        warningNotification.body=lines.join("\n")
        warningNotification.previewSummary=headline
        warningNotification.previewBody=first.places.join(", ")
        warningNotification.urgency=w.level==="RED"?Notification.Critical:Notification.Normal
        warningNotification.replacesId=0
        warningNotification.publish()
        alertLedger=result.ledger
        lastAlertAt=now
        if(!weather.put("warningAlertLedger",alertLedger))alertError=qsTr("Unable to persist alert history; alerts may repeat after restart.")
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
            if(xhr.status!==200){if(xhr.status===429)retryAfter=Date.now()+900000;failed(xhr.status===401||xhr.status===403?qsTr("Warnings key rejected. Check your separate NSWWS subscription."):xhr.status===429?qsTr("Warnings API quota reached."):qsTr("Warning request failed (")+xhr.status+").");return}
            try{callback(xhr.responseText)}catch(e){failed(qsTr("Unable to read official warnings: ")+e.message)}
        }
        try{xhr.open("GET",url);xhr.setRequestHeader("apikey",apiKey);timeout.start();xhr.send()}
        catch(e){cancel();failed(qsTr("Unable to send warning request."))}
    }
    function success(){now=Date.now();checkedAt=now;errorMessage="";loading=false;retryAfter=0;try{notifyFresh()}catch(e){alertError=qsTr("Unable to publish notification.")}}
    function refresh(){
        now=Date.now()
        if(!configured||keyBusy||loading||now<retryAfter)return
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
    function dateTime(ms){return Qt.formatDateTime(new Date(ms),"ddd d MMM, hh:mm")+qsTr(" (device time)")}
    function colour(level){return level==="RED"?"#D32F2F":level==="AMBER"?"#E89422":"#EBCB38"}
}
