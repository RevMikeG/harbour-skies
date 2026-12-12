import QtQuick 2.6
import "DwdForecast.js" as Dwd

Item {
    id:buffer
    property bool forecastActive:false
    property string viewportKey:""
    property string requestedUrl:""
    property var requestedFrame:null
    property int frontIndex:0
    property string failedUrl:""
    readonly property var front:frontIndex===0?slotA:slotB
    readonly property var pending:frontIndex===0?slotB:slotA
    readonly property bool frontValid:forecastActive&&Dwd.canDisplay(front,viewportKey,Image.Ready)
    readonly property var displayedFrame:frontValid?front.frameData:null
    readonly property bool nativePalette:frontValid&&front.nativePalette
    readonly property int loadStatus:!forecastActive||!requestedUrl?Image.Null:
        frontValid&&Dwd.matchesRequest(front,viewportKey,requestedUrl)?Image.Ready:
        failedUrl===requestedUrl?Image.Error:
        Dwd.matchesRequest(pending,viewportKey,requestedUrl)&&pending.imageStatus===Image.Error?Image.Error:Image.Loading

    function reconcile(){
        if(!front||!pending)return
        if(!forecastActive||!viewportKey){
            watchdog.stop();failedUrl=""
            slotA.clear();slotB.clear()
            return
        }
        if(!frontValid)front.clear()
        if(!requestedUrl){
            watchdog.stop();pending.clear();failedUrl=""
            return
        }
        if(frontValid&&Dwd.matchesRequest(front,viewportKey,requestedUrl)){
            watchdog.stop();pending.clear();failedUrl=""
            return
        }
        if(Dwd.matchesRequest(pending,viewportKey,requestedUrl)){
            settle()
            return
        }
        // Coalesce changes to the selected time or map geometry; a late
        // reply for an obsolete selection must never become visible.
        watchdog.stop();pending.clear();failedUrl=""
        pending.viewKey=viewportKey
        pending.frameData=requestedFrame
        watchdog.restart()
        pending.sourceUrl=requestedUrl
        settle()
    }
    function settle(){
        if(!forecastActive||!front||!pending||
            !Dwd.matchesRequest(pending,viewportKey,requestedUrl))return
        if(pending.imageStatus===Image.Error){
            watchdog.stop();failedUrl=requestedUrl
            return
        }
        if(!Dwd.canDisplay(pending,viewportKey,Image.Ready))return
        watchdog.stop();failedUrl=""
        frontIndex=1-frontIndex
        pending.clear()
    }
    onRequestedUrlChanged:refreshTimer.restart()
    onViewportKeyChanged:refreshTimer.restart()
    onForecastActiveChanged:refreshTimer.restart()
    Component.onCompleted:refreshTimer.restart()
    Timer {id:refreshTimer;interval:80;onTriggered:buffer.reconcile()}
    Timer {
        id:watchdog;interval:45000
        onTriggered:{
            if(buffer.forecastActive&&Dwd.matchesRequest(buffer.pending,buffer.viewportKey,buffer.requestedUrl)){
                buffer.failedUrl=buffer.requestedUrl
                buffer.pending.clear()
            }
        }
    }
    DwdFrame {
        id:slotA;anchors.fill:parent
        visible:buffer.frontIndex===0&&buffer.frontValid
        onImageStatusChanged:buffer.settle()
    }
    DwdFrame {
        id:slotB;anchors.fill:parent
        visible:buffer.frontIndex===1&&buffer.frontValid
        onImageStatusChanged:buffer.settle()
    }
}
