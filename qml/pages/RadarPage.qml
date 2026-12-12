import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../components/RadarMap.js" as Geo
import "../components/DwdForecast.js" as Dwd

Page {
    id: page
    // Map dragging must not trigger PageStack backward navigation.
    backNavigation: false
    property var weather
    property var warnings
    allowedOrientations: Orientation.All
    property bool radarEnabled:false
    property bool showWarnings:true
    property bool showCoverage:true
    property bool forecastEnabled:false
    property var pastFrames:[]
    property var forecastFrames:[]
    property var forecastRequest:null
    property bool forecastLoading:false
    property string forecastError:""
    property real lastForecastFetch:0
    property bool updatingFrames:false
    readonly property bool mapEnabled:radarEnabled||forecastEnabled
    readonly property bool predicted:!!frame&&frame.kind==="forecast"
    readonly property var forecastView:Dwd.viewport(centerX,centerY,world,map.width,map.height)
    readonly property var shownForecastFrame:forecastBuffer.displayedFrame||frame
    property var frames:[]
    property int frameIndex:-1
    property bool playing:false
    property var request:null
    property string errorMessage:""
    property bool loading:false
    property real lastFetch:0
    property real now:Date.now()
    readonly property var frame:frameIndex>=0 && frameIndex<frames.length?frames[frameIndex]:null
    property int zoom:6
    property real centerX:0.5
    property real centerY:0.5
    property real panX:0
    property real panY:0
    property bool pinching:false
    property bool retrying:false
    property int revision:0
    readonly property real tileSize:Math.max(384,Math.ceil(Math.max(map.width,map.height)/2.3))
    readonly property real world:Math.pow(2,zoom)*tileSize
    readonly property var tileList:map.width>0&&map.height>0?Geo.tiles(centerX,centerY,zoom,tileSize,map.width,map.height):[]
    readonly property var visibleWarnings:warnings?warnings.items.filter(function(w){return w.to>warnings.now}):[]
    function recenter(){
        var p=Geo.project(weather.longitude,weather.latitude)
        centerX=Geo.wrap(p.x);centerY=p.y
        panX=0;panY=0
    }
    function moveBy(dx,dy){
        centerX=Geo.wrap(centerX-dx/world)
        centerY=Math.max(0,Math.min(1,centerY-dy/world))
        panX=0;panY=0
    }
    function changeZoom(delta){
        playing=false
        zoom=Math.max(2,Math.min(7,zoom+delta))
    }
    function rebuildFrames(preferLatest){
        var old=frame
        updatingFrames=true
        frames=(radarEnabled?pastFrames:[]).concat(forecastEnabled?forecastFrames:[])
        var target=radarEnabled&&pastFrames.length?pastFrames.length-1:frames.length?0:-1
        if(!preferLatest&&old)for(var i=0;i<frames.length;i++)
            if(frames[i].time===old.time&&frames[i].kind===old.kind){target=i;break}
        frameIndex=target
        updatingFrames=false
    }
    function refreshForecast(){
        if(!forecastEnabled||forecastLoading||Date.now()-lastForecastFetch<60000)return
        forecastLoading=true;forecastError="";lastForecastFetch=Date.now()
        var xhr=new XMLHttpRequest();forecastRequest=xhr
        xhr.onreadystatechange=function(){
            if(xhr.readyState!==XMLHttpRequest.DONE||page.forecastRequest!==xhr)return
            forecastTimeout.stop();forecastRequest=null;forecastLoading=false
            try{
                if(xhr.status!==200)throw Error("HTTP "+xhr.status)
                forecastFrames=Dwd.manifest(xhr.responseText,Date.now())
                rebuildFrames(false)
            }catch(e){forecastError=qsTr("DWD forecast unavailable")}
        }
        try{xhr.open("GET",Dwd.capabilitiesUrl);forecastTimeout.start();xhr.send()}
        catch(e){stopForecast();forecastError=qsTr("DWD forecast unavailable")}
    }
    function stopForecast(){
        forecastTimeout.stop()
        var old=forecastRequest;forecastRequest=null
        if(old)old.abort()
        forecastLoading=false
    }
    function applyLayers(radar,forecast,warn,coverage){
        playing=false
        radarEnabled=radar;forecastEnabled=forecast;showWarnings=warn;showCoverage=coverage
        weather.put("radarOptIn",radar)
        weather.put("radarLayers",{warnings:warn,coverage:coverage,forecast:forecast})
        if(!radar){stopRequest();pastFrames=[];errorMessage="";lastFetch=0}
        if(!forecast){stopForecast();forecastFrames=[];forecastError="";lastForecastFetch=0}
        rebuildFrames(false)
        if(radar)refresh()
        if(forecast)refreshForecast()
    }
    function activeFrameState(){
        if(!frame)return "unavailable"
        if(!predicted)return tileState("radar")
        if(!forecastView)return "unavailable"
        return forecastBuffer.loadStatus===Image.Error?"error":forecastBuffer.loadStatus===Image.Ready?"ready":"loading"
    }
    function refresh(){
        if(!radarEnabled||loading||Date.now()-lastFetch<60000)return
        playing=false;errorMessage="";loading=true;lastFetch=Date.now()
        var xhr=new XMLHttpRequest();request=xhr
        xhr.onreadystatechange=function(){
            if(xhr.readyState!==XMLHttpRequest.DONE||page.request!==xhr)return
            timeout.stop();request=null;loading=false
            try{
                if(xhr.status!==200)throw Error(qsTr("Radar feed unavailable (")+xhr.status+")")
                var updated=Geo.manifest(JSON.parse(xhr.responseText),Date.now())
                var firstRadar=!pastFrames.length
                pastFrames=updated;rebuildFrames(firstRadar);now=Date.now()
            }catch(e){errorMessage=e.message}
        }
        try{xhr.open("GET","https://api.rainviewer.com/public/weather-maps.json");timeout.start();xhr.send()}
        catch(e){timeout.stop();request=null;loading=false;errorMessage=qsTr("Unable to request radar")}
    }
    function tileState(kind){
        var busy=false,failed=false
        for(var i=0;i<tileRepeater.count;i++){
            var t=tileRepeater.itemAt(i)
            if(!t)continue
            var s=kind==="base"?t.baseStatus:kind==="radar"?t.radarStatus:t.coverageStatus
            if(s===Image.Error)failed=true
            if(s===Image.Loading||s===Image.Null)busy=true
        }
        return failed?"error":busy?"loading":"ready"
    }
    function updateTiles(){
        revision++
        if(frame&&activeFrameState()==="error")playing=false
    }
    function retryTiles(){retrying=true;retryTimer.restart()}
    function stopRequest(){timeout.stop();var old=request;request=null;if(old)old.abort();loading=false}
    Component.onCompleted:{
        recenter()
        radarEnabled=weather.get("radarOptIn")===true
        var layers=weather.get("radarLayers")
        if(layers){showWarnings=layers.warnings!==false;showCoverage=layers.coverage!==false;forecastEnabled=layers.forecast===true}
        if(radarEnabled)refresh()
        if(forecastEnabled)refreshForecast()
    }
    Component.onDestruction:{stopRequest();stopForecast()}
    onStatusChanged:if(status!==PageStatus.Active)playing=false
    Timer {id:forecastStatusTimer;interval:1;onTriggered:page.updateTiles()}
    Timer {id:retryTimer;interval:150;onTriggered:page.retrying=false}
    Timer {id:timeout;interval:20000;onTriggered:{page.stopRequest();page.errorMessage=qsTr("Radar request timed out.")}}
    Timer {id:forecastTimeout;interval:45000;onTriggered:{page.stopForecast();page.forecastError=qsTr("DWD forecast request timed out.")}}
    Timer {interval:60000;repeat:true;running:page.status===PageStatus.Active&&page.mapEnabled&&Qt.application.state===Qt.ApplicationActive;onTriggered:{
        page.now=Date.now()
        if(!page.playing&&page.now-page.lastFetch>300000)page.refresh()
        if(!page.playing&&page.now-page.lastForecastFetch>900000)page.refreshForecast()
    }}
    Timer {
        interval:page.predicted?1500:650;repeat:true;running:page.playing&&page.status===PageStatus.Active&&Qt.application.state===Qt.ApplicationActive
        onTriggered:{
            var state=page.activeFrameState()
            if(state==="error"||state==="unavailable"){page.playing=false;return}
            if(state==="ready"&&page.frames.length>1)page.frameIndex=(page.frameIndex+1)%page.frames.length
        }
    }
    Column {
        id:header;width:parent.width
        PageHeader {title: qsTr("Weather map");description:weather.locationName}
        Row {
            x:Theme.horizontalPageMargin;width:parent.width-2*x;spacing:Theme.paddingSmall
            Button {width:(parent.width-2*parent.spacing)/3;text: qsTr("Back");onClicked:{page.playing=false;pageStack.pop()}}
            Button {width:(parent.width-2*parent.spacing)/3;text: qsTr("Centre");onClicked:{page.playing=false;page.recenter()}}
            Button {width:(parent.width-2*parent.spacing)/3;text: qsTr("Layers");onClicked:pageStack.push(Qt.resolvedUrl("RadarLayersPage.qml"),{radarPage:page})}
        }
        Label {
            x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor
            text:page.predicted?qsTr("ICON-EU forecast · ")+Qt.formatDateTime(new Date(page.shownForecastFrame.time*1000),"ddd hh:mm")+qsTr(" (device time)")+(page.now-page.shownForecastFrame.run*1000>43200000?qsTr(" · stale"):""):page.radarEnabled?(page.errorMessage!==""?page.errorMessage:page.loading?qsTr("Checking radar…"):page.frame?qsTr("Observed radar · ")+Qt.formatDateTime(new Date(page.frame.time*1000),"ddd hh:mm")+qsTr(" (device time)")+(page.now-page.pastFrames[page.pastFrames.length-1].time*1000>1800000?qsTr(" · stale"):""):qsTr("No radar available")):page.forecastEnabled?qsTr("No forecast available"):qsTr("Radar disabled · enable in Layers")
        }
        Label {
            x:Theme.horizontalPageMargin;width:parent.width-2*x
            visible:page.forecastEnabled
            wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor
            text:page.forecastError!==""?page.forecastError:page.forecastLoading?qsTr("Checking DWD forecast…"):page.predicted?qsTr("Model run · ")+Qt.formatDateTime(new Date(page.shownForecastFrame.run*1000),"ddd hh:mm")+qsTr(" (device time)"):qsTr("DWD forecast enabled")
        }
    }
    Rectangle {
        id:map;anchors.top:header.bottom;anchors.bottom:controls.top;width:parent.width;clip:true;color:"#d3dce0"
        Item {
            id:scene;width:parent.width;height:parent.height;x:page.panX;y:page.panY
            Repeater {
                id:tileRepeater;model:page.tileList
                delegate:Item {
                    x:modelData.px;y:modelData.py;width:page.tileSize;height:width
                    readonly property int baseStatus:baseTile.status
                    readonly property int radarStatus:radarTile.status
                    readonly property int coverageStatus:coverageTile.status
                    Image {
                        id:baseTile;anchors.fill:parent;cache:true;asynchronous:true
                        source:"https://tile.openstreetmap.org/"+page.zoom+"/"+modelData.x+"/"+modelData.y+".png"
                        onStatusChanged:page.updateTiles()
                    }
                    Image {
                        id:radarTile;anchors.fill:parent;cache:true;asynchronous:true
                        source:page.radarEnabled&&!page.retrying&&page.frame&&!page.predicted?Geo.radarUrl(page.frame,page.zoom,modelData.x,modelData.y):""
                        opacity:0.82;onStatusChanged:page.updateTiles()
                    }
                    Image {
                        id:coverageTile;anchors.fill:parent;cache:true;asynchronous:true
                        source:page.radarEnabled&&!page.retrying&&page.showCoverage&&page.frame&&!page.predicted?Geo.coverageUrl(page.zoom,modelData.x,modelData.y):""
                        opacity:0.42;onStatusChanged:page.updateTiles()
                    }
                }
            }
            Item {
                id:forecastOverlay
                visible:page.predicted&&page.forecastEnabled&&!!page.forecastView
                x:page.forecastView?page.forecastView.x:0
                y:page.forecastView?page.forecastView.y:0
                width:page.forecastView?page.forecastView.w:0
                height:page.forecastView?page.forecastView.h:0
                opacity:0.82
                DwdFrameBuffer {
                    id:forecastBuffer;anchors.fill:parent
                    forecastActive:page.predicted&&page.forecastEnabled&&!!page.forecastView
                    viewportKey:Dwd.viewportKey(page.forecastView)
                    requestedUrl:forecastActive&&!page.retrying?Dwd.mapUrl(page.frame,page.forecastView):""
                    requestedFrame:page.frame
                    onLoadStatusChanged:forecastStatusTimer.restart()
                }
                Rectangle {
                    anchors.fill:parent;color:"transparent";border.width:2;border.color:"#505050"
                    visible:!!page.forecastView&&page.forecastView.partial
                }
            }
            ResumeCanvas {
                id:boundaries;anchors.fill:parent
                property var items:page.showWarnings?page.visibleWarnings:[]
                property real cx:page.centerX;property real cy:page.centerY
                property int mapZoom:page.zoom;property real ts:page.tileSize
                onItemsChanged:requestPaint();onCxChanged:requestPaint();onCyChanged:requestPaint();onMapZoomChanged:requestPaint();onTsChanged:requestPaint();onWidthChanged:requestPaint();onHeightChanged:requestPaint()
                onPaint:{
                    var c=getContext("2d");c.clearRect(0,0,width,height)
                    for(var i=0;i<items.length;i++){
                        var w=items[i],g=w.geometry,polys=g.type==="Polygon"?[g.coordinates]:g.coordinates
                        for(var j=0;j<polys.length;j++)for(var k=0;k<polys[j].length;k++){
                            var ring=polys[j][k];c.beginPath()
                            for(var n=0;n<ring.length;n++){
                                var p=Geo.point(ring[n][0],ring[n][1],cx,cy,mapZoom,ts,width,height)
                                if(n===0)c.moveTo(p.x,p.y);else c.lineTo(p.x,p.y)
                            }
                            c.closePath();c.strokeStyle="#303030";c.lineWidth=6;c.stroke();c.strokeStyle=warnings.colour(w.level);c.lineWidth=3;c.stroke()
                        }
                    }
                }
            }
            Repeater {
                model:weather.locations
                delegate:Item {
                    property var position:Geo.point(modelData.longitude,modelData.latitude,page.centerX,page.centerY,page.zoom,page.tileSize,scene.width,scene.height)
                    x:position.x-width/2;y:position.y-height/2;width:Theme.paddingLarge;height:width
                    Rectangle {anchors.fill:parent;radius:width/2;color:index===weather.selected?"#0876c9":"#ffffff";border.color:"#273641";border.width:2}
                    Rectangle {anchors.top:parent.bottom;anchors.topMargin:Theme.paddingSmall;anchors.horizontalCenter:parent.horizontalCenter;width:placeText.implicitWidth+Theme.paddingSmall;height:placeText.implicitHeight+4;radius:3;color:"#eaffffff"
                        Text {id:placeText;anchors.centerIn:parent;text:modelData.name;color:"#222222";font.pixelSize:Theme.fontSizeExtraSmall;textFormat:Text.PlainText}
                    }
                }
            }
        }
        PinchArea {
            anchors.fill:parent
            onPinchStarted:{page.pinching=true;page.playing=false;page.panX=0;page.panY=0}
            onPinchFinished:{page.pinching=false;if(pinch.scale>1.2)page.changeZoom(1);else if(pinch.scale<0.83)page.changeZoom(-1)}
            MouseArea {
                anchors.fill:parent
                property real sx:0;property real sy:0
                onPressed:{sx=mouse.x;sy=mouse.y;page.playing=false}
                onPositionChanged:if(pressed&&!page.pinching){page.panX=mouse.x-sx;page.panY=mouse.y-sy}
                onReleased:if(!page.pinching)page.moveBy(page.panX,page.panY)
                onCanceled:{page.panX=0;page.panY=0}
            }
        }
        Column {
            anchors.right:parent.right;anchors.top:parent.top;anchors.margins:Theme.paddingSmall;spacing:Theme.paddingSmall
            Repeater {
                model:[{label:"+",delta:1},{label:"−",delta:-1}]
                delegate:Rectangle {
                    width:Theme.itemSizeSmall;height:width;radius:5;color:"#eaffffff";border.color:"#777777"
                    Text {anchors.centerIn:parent;text:modelData.label;color:"#222222";font.pixelSize:Theme.fontSizeLarge}
                    MouseArea {anchors.fill:parent;onClicked:page.changeZoom(modelData.delta)}
                }
            }
        }
        Rectangle {
            anchors.left:parent.left;anchors.top:parent.top;anchors.margins:Theme.paddingSmall;width:Math.min(parent.width-Theme.itemSizeSmall-3*Theme.paddingSmall,mapStatus.implicitWidth+2*Theme.paddingSmall);height:mapStatus.implicitHeight+Theme.paddingSmall;radius:4;color:"#eaffffff"
            Text {
                id:mapStatus;anchors.centerIn:parent;width:parent.width-2*Theme.paddingSmall;wrapMode:Text.WordWrap;color:"#222222";font.pixelSize:Theme.fontSizeExtraSmall
                text:{
                    var r=page.revision
                    var base=page.tileState("base"),radar=page.tileState("radar"),coverage=page.tileState("coverage")
                    if(base==="error")return qsTr("Base map unavailable")
                    if(page.predicted){
                        if(!page.forecastView)return qsTr("Outside ICON-EU forecast coverage")
                        if(forecastBuffer.loadStatus===Image.Error)return forecastBuffer.displayedFrame?qsTr("Forecast unavailable · previous frame shown"):qsTr("Forecast map unavailable / rate limited")
                        if(forecastBuffer.loadStatus!==Image.Ready)return forecastBuffer.displayedFrame?qsTr("Showing previous frame · loading selection…"):qsTr("Loading forecast map…")
                        if(page.forecastView.partial)return qsTr("Forecast only inside outlined area")
                        return qsTr("Zoom ")+page.zoom+(page.showWarnings&&!warnings.fresh?qsTr(" · warning data not current"):"")
                    }
                    if(page.radarEnabled&&page.frame&&radar==="error")return qsTr("Radar tiles unavailable / rate limited")
                    if(page.radarEnabled&&page.frame&&radar==="loading")return qsTr("Loading radar tiles…")
                    if(page.radarEnabled&&page.frame&&page.showCoverage&&coverage==="error")return qsTr("Radar coverage unknown")
                    return qsTr("Zoom ")+page.zoom+(page.showWarnings&&!warnings.fresh?qsTr(" · warning data not current"):"")
                }
            }
        }
        Rectangle {
            anchors.bottom:parent.bottom;anchors.right:parent.right;color:"#efffffff";width:Math.min(parent.width,attribution.implicitWidth+Theme.paddingSmall);height:attribution.implicitHeight+4
            Text {id:attribution;anchors.centerIn:parent;text:"© OpenStreetMap contributors"+(page.predicted?" · DWD / ICON-EU"+(forecastBuffer.nativePalette?"":" · "+qsTr("Recoloured")):page.radarEnabled?" · Weather data by RainViewer":"");font.pixelSize:Theme.fontSizeExtraSmall;color:"#222222"}
            MouseArea {anchors.fill:parent;onClicked:pageStack.push(Qt.resolvedUrl("RadarLayersPage.qml"),{radarPage:page})}
        }
    }
    Column {
        id:controls;anchors.bottom:parent.bottom;width:parent.width;spacing:Theme.paddingSmall
        Slider {id:timeline;width:parent.width;minimumValue:0;maximumValue:Math.max(1,page.frames.length-1);stepSize:1;enabled:page.mapEnabled&&page.frames.length>1;value:Math.max(0,page.frameIndex);label:page.frame?Qt.formatDateTime(new Date(page.frame.time*1000),"ddd hh:mm"):qsTr("Precipitation timeline");onValueChanged:if(!page.updatingFrames&&page.frames.length && Math.round(value)!==page.frameIndex){page.playing=false;page.frameIndex=Math.min(page.frames.length-1,Math.round(value))}}
        Row {
            x:Theme.horizontalPageMargin;width:parent.width-2*x;spacing:Theme.paddingSmall
            Button {width:(parent.width-parent.spacing)/2;enabled:page.mapEnabled&&page.frames.length>1;text:page.playing?qsTr("Pause"):qsTr("Play");onClicked:{if(page.playing){page.playing=false}else{page.playing=true;if(page.activeFrameState()==="error"||page.activeFrameState()==="unavailable")page.playing=false}}}
            Button {width:(parent.width-parent.spacing)/2;text: qsTr("Latest");enabled:page.mapEnabled;onClicked:{page.playing=false;page.rebuildFrames(true);page.retryTiles();page.refresh();page.refreshForecast()}}
        }
        Row {
            x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:page.radarEnabled&&!page.predicted
            Repeater {model:[{c:"#88ddee",t:"15"},{c:"#00a3e0",t:"20"},{c:"#005588",t:"30"},{c:"#ffaa00",t:"40"},{c:"#ff4400",t:"45"}];delegate:Column {width:(controls.width-2*Theme.horizontalPageMargin)/5;Rectangle {width:parent.width;height:Theme.paddingSmall;color:modelData.c}Label {anchors.horizontalCenter:parent.horizontalCenter;text:modelData.t;font.pixelSize:Theme.fontSizeExtraSmall}}}
        }
        Row {
            x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:page.predicted&&!forecastBuffer.nativePalette
            Repeater {model:Dwd.forecastColours;delegate:Column {
                width:(controls.width-2*Theme.horizontalPageMargin)/7
                Rectangle {width:parent.width;height:Theme.paddingSmall;color:modelData}
                Label {anchors.horizontalCenter:parent.horizontalCenter;text:Dwd.levels[index];font.pixelSize:Theme.fontSizeExtraSmall}
            }}
        }
        Column {
            x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:page.predicted&&forecastBuffer.nativePalette
            Repeater {model:2;delegate:Row {
                id:nativeRow
                property int offset:index*7
                width:parent.width
                Repeater {model:7;delegate:Column {
                    width:(controls.width-2*Theme.horizontalPageMargin)/7
                    Rectangle {width:parent.width;height:Theme.paddingSmall;color:Dwd.nativeColours[nativeRow.offset+index]}
                    Label {anchors.horizontalCenter:parent.horizontalCenter;text:Dwd.levels[nativeRow.offset+index];font.pixelSize:Theme.fontSizeExtraSmall}
                }}
            }}
        }
        Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:page.predicted?qsTr("Predicted precipitation (mm/1h) · not observed radar"):page.radarEnabled?qsTr("Radar reflectivity (dBZ) · ")+(page.showCoverage?qsTr("shaded areas: no coverage"):qsTr("coverage mask off"))+qsTr(" · not a forecast"):qsTr("Pan or pinch to zoom. Warning boundaries appear when available.")}
    }
}
