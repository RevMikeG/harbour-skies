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
    property bool busy:false
    readonly property var front:frontIndex===0?slotA:slotB
    readonly property var pending:frontIndex===0?slotB:slotA
    readonly property bool frontValid:forecastActive&&Dwd.canDisplay(front,viewportKey,Image.Ready)
    readonly property var displayedFrame:frontValid?front.frameData:null
    readonly property bool nativePalette:palette.status===ShaderEffect.Error
    readonly property int loadStatus:!forecastActive||!requestedUrl?Image.Null:
        frontValid&&Dwd.matchesRequest(front,viewportKey,requestedUrl)?Image.Ready:
        failedUrl===requestedUrl?Image.Error:Image.Loading

    // All mutations happen on a timer, never inside an Image status signal.
    function queueReconcile(){if(!refreshTimer.running)refreshTimer.start()}
    function reconcile(){
        if(busy||!front||!pending)return
        busy=true
        try {
            // Snapshot both slots before any property writes. Bindings can
            // update synchronously; never re-resolve pending mid-transition.
            var shown=front, next=pending
            var key=viewportKey, url=requestedUrl
            if(!forecastActive||!key){
                watchdog.stop();failedUrl=""
                slotA.clear();slotB.clear()
                return
            }
            if(!Dwd.canDisplay(shown,key,Image.Ready))shown.clear()
            if(!url){
                watchdog.stop();next.clear();failedUrl=""
                return
            }
            if(Dwd.canDisplay(shown,key,Image.Ready)&&Dwd.matchesRequest(shown,key,url)){
                watchdog.stop();failedUrl=""
                // Retain the other slot until needed. No texture teardown
                // immediately after a swap.
                return
            }
            if(failedUrl===url)return
            if(Dwd.matchesRequest(next,key,url)){
                if(next.imageStatus===Image.Error){
                    watchdog.stop();failedUrl=url
                    return
                }
                if(Dwd.canDisplay(next,key,Image.Ready)){
                    watchdog.stop();failedUrl=""
                    frontIndex=1-frontIndex
                    // Do not clear the previous front during this event.
                    return
                }
                return
            }
            watchdog.stop()
            next.clear()
            failedUrl=""
            next.viewKey=key
            next.frameData=requestedFrame
            watchdog.restart()
            next.sourceUrl=url
        } finally {busy=false}
    }
    onRequestedUrlChanged:{failedUrl="";queueReconcile()}
    onViewportKeyChanged:queueReconcile()
    onForecastActiveChanged:queueReconcile()
    Component.onCompleted:queueReconcile()
    Timer {id:refreshTimer;interval:80;repeat:false;onTriggered:buffer.reconcile()}
    Timer {
        id:watchdog;interval:45000
        onTriggered:{
            if(buffer.forecastActive&&Dwd.matchesRequest(buffer.pending,buffer.viewportKey,buffer.requestedUrl)){
                // Mark failure without mutating a live image source here.
                buffer.failedUrl=buffer.requestedUrl
            }
        }
    }
    DwdFrame {
        id:slotA;anchors.fill:parent
        showNative:buffer.frontIndex===0&&buffer.frontValid&&buffer.nativePalette
        onImageStatusChanged:buffer.queueReconcile()
    }
    DwdFrame {
        id:slotB;anchors.fill:parent
        showNative:buffer.frontIndex===1&&buffer.frontValid&&buffer.nativePalette
        onImageStatusChanged:buffer.queueReconcile()
    }
    // One shader for the entire forecast layer; keep both image objects
    // alive and change only the selected texture after a successful load.
    ShaderEffect {
        id:palette
        anchors.fill:parent
        property variant source:buffer.frontIndex===0?slotA.texture:slotB.texture
        visible:buffer.frontValid&&!buffer.nativePalette
        fragmentShader:Dwd.shader()
    }
}
