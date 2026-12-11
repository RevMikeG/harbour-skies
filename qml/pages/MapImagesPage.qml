import QtQuick 2.6
import Sailfish.Silica 1.0
import "../providers/MapImages.js" as Maps

Page {
    id: page
    property var weather
    allowedOrientations: Orientation.All
    property string apiKey:""
    property bool keyBusy:false
    property bool loading:false
    property bool playing:false
    property int requestToken:0
    property int orderIndex:-1
    property int layerIndex:-1
    property int frameIndex:-1
    property var orders:[]
    property var layers:[]
    property string requestKind:""
    property string errorMessage:""
    property url frameUrl:""
    property real mapZoom:1
    readonly property var frames:layerIndex>=0&&layerIndex<layers.length?layers[layerIndex].frames:[]
    readonly property var frame:frameIndex>=0&&frameIndex<frames.length?frames[frameIndex]:null

    function stop() {
        playing=false
        scrubTimer.stop()
        requestToken++
        mapImages.cancel()
        loading=false
    }
    function saveKey() {
        if(!keyField.text.trim()||keyBusy)return
        stop()
        apiKey=keyField.text.trim()
        keyBusy=true
        errorMessage=""
        skiesPlatform.storeKey("maps",apiKey)
    }
    function refresh() {
        if(keyBusy||!apiKey)return
        stop()
        errorMessage=""
        frameUrl=""
        orders=[];layers=[];orderIndex=-1;layerIndex=-1;frameIndex=-1
        requestKind="orders";loading=true;requestToken++
        mapImages.orders(apiKey,requestToken)
    }
    function chooseOrder(index) {
        stop()
        errorMessage=""
        orderIndex=index;layers=[];layerIndex=-1;frameIndex=-1;frameUrl=""
        if(index<0||index>=orders.length)return
        requestKind="catalogue";loading=true;requestToken++
        mapImages.catalogue(apiKey,orders[index].id,requestToken)
    }
    function chooseLayer(index) {
        stop()
        layerIndex=index;frameIndex=-1;frameUrl=""
        showFrame(Maps.nearest(frames,Date.now()))
    }
    function showFrame(index) {
        if(orderIndex<0||index<0||index>=frames.length)return
        scrubTimer.stop()
        frameIndex=index
        frameUrl=""
        errorMessage="";requestKind="frame";loading=true;requestToken++
        mapImages.frame(apiKey,orders[orderIndex].id,frames[index].id,requestToken)
    }
    function layerLabel(id) {
        if(id==="mean_sea_level_pressure")return qsTr("Mean sea level pressure")
        if(id==="temperature_at_surface")return qsTr("Surface temperature")
        if(id==="precipitation_rate")return qsTr("Precipitation rate")
        if(id==="total_cloud_cover")return qsTr("Cloud cover")
        return id.replace(/_/g," ")
    }
    function errorText(reason, statusCode) {
        if(statusCode===401||statusCode===403)return qsTr("Map Images API key or subscription rejected.")
        if(statusCode===404)return qsTr("Forecast image or order unavailable. Refresh orders.")
        if(statusCode===429||reason==="quota")return qsTr("Map image download limit reached.")
        if(reason==="timeout")return qsTr("Map request timed out.")
        if(reason==="image")return qsTr("The provider did not return a supported PNG image.")
        if(reason==="cache")return qsTr("Unable to save the forecast image.")
        return qsTr("Map request failed.")+(statusCode?" ("+statusCode+")":"")
    }
    Component.onCompleted:{
        if(weather.get("mapImagesKeyStored")===true){
            keyBusy=true;skiesPlatform.readKey("maps")
        }
    }
    Component.onDestruction:mapImages.cancel()
    onStatusChanged:if(status!==PageStatus.Active){playing=false;scrubTimer.stop()}
    Connections {
        target:skiesPlatform
        onKeyRead:if(slot==="maps"){
            page.keyBusy=false
            if(ok){page.apiKey=value;keyField.text=value;page.refresh()}
            else page.errorMessage=qsTr("Unable to read Map Images key. Re-enter it below.")
        }
        onKeyStored:if(slot==="maps"){
            page.keyBusy=false
            if(ok){
                if(!weather.put("mapImagesKeyStored",true)){
                    page.errorMessage=qsTr("Unable to save local settings.")
                    return
                }
                page.refresh()
            }else page.errorMessage=qsTr("Secure storage failed. Map Images key was not saved.")
        }
    }
    Connections {
        target:mapImages
        onMetadataReady:{
            if(token!==page.requestToken)return
            page.loading=false
            try{
                var data=JSON.parse(json)
                if(page.requestKind==="orders"){
                    page.orders=Maps.orders(data)
                    if(!page.orders.length)page.errorMessage=qsTr("No Map Images orders. Create an order in DataHub.")
                    else page.chooseOrder(0)
                }else if(page.requestKind==="catalogue"){
                    page.layers=Maps.catalogue(data)
                    if(!page.layers.length)page.errorMessage=qsTr("No supported dated forecast images in this order.")
                    else {
                        var preferred=0
                        for(var i=0;i<page.layers.length;i++)if(page.layers[i].id==="precipitation_rate")preferred=i
                        page.chooseLayer(preferred)
                    }
                }
            }catch(e){page.errorMessage=qsTr("Unexpected Map Images catalogue.")}
        }
        onImageReady:{
            if(token!==page.requestToken)return
            page.frameUrl=url
            page.loading=false
        }
        onFailed:{
            if(token!==page.requestToken)return
            page.loading=false;page.playing=false;page.frameUrl=""
            page.errorMessage=page.errorText(reason,status)
        }
    }
    Timer {
        id:scrubTimer
        interval:250;repeat:false
        property int pending:-1
        onTriggered:if(pending!==page.frameIndex&&pending>=0&&pending<page.frames.length)page.showFrame(pending)
    }
    Timer {
        interval:900;repeat:true
        running:page.playing&&page.status===PageStatus.Active&&Qt.application.state===Qt.ApplicationActive
        onTriggered:if(!page.loading&&forecastImage.status===Image.Ready){
            if(page.frameIndex+1>=page.frames.length)page.playing=false
            else page.showFrame(page.frameIndex+1)
        }
    }
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        PullDownMenu {
            MenuItem {text:qsTr("Refresh map orders");enabled:!!page.apiKey&&!page.keyBusy;onClicked:page.refresh()}
        }
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            PageHeader {title:qsTr("Forecast maps");description:"Met Office DataHub"}
            TextField {
                id:keyField;width:parent.width;label:qsTr("Map Images API key")
                placeholderText:qsTr("Paste your Map Images key")
                echoMode:TextInput.Password;enabled:!page.keyBusy
                inputMethodHints:Qt.ImhSensitiveData|Qt.ImhNoPredictiveText|Qt.ImhNoAutoUppercase
            }
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:qsTr("Save key and load maps");enabled:!page.keyBusy&&keyField.text.trim().length>0;onClicked:page.saveKey()}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:qsTr("Create Map Images data orders in your DataHub account. The key is stored using Sailfish Secrets.")}
            ComboBox {
                label:qsTr("Data order");visible:page.orders.length>0
                currentIndex:page.orderIndex
                menu:ContextMenu {
                    Repeater {
                        model:page.orders
                        MenuItem {text:modelData.name;onClicked:if(index!==page.orderIndex)page.chooseOrder(index)}
                    }
                }
            }
            ComboBox {
                label:qsTr("Weather layer");visible:page.layers.length>0
                currentIndex:page.layerIndex
                menu:ContextMenu {
                    Repeater {
                        model:page.layers
                        MenuItem {text:page.layerLabel(modelData.id);onClicked:if(index!==page.layerIndex)page.chooseLayer(index)}
                    }
                }
            }
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:!!page.frame;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;text:page.frame?qsTr("Valid: %1 UTC · +%2 h").arg(page.frame.valid.slice(0,16).replace("T"," ")).arg(page.frame.hour):""}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:!!page.frame;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:page.frame?qsTr("Model run: %1 UTC").arg(page.frame.run.slice(0,16).replace("T"," ")):""}
            Item {
                width:parent.width
                height:Math.max(Theme.itemSizeHuge*2, width*0.75)
                visible:page.frames.length>0
                Rectangle {anchors.fill:parent;color:"#ffffff"}
                Flickable {
                    id:mapViewport
                    anchors.fill:parent;clip:true
                    contentWidth:width*page.mapZoom;contentHeight:height*page.mapZoom
                    interactive:page.mapZoom>1
                    Image {
                    id:forecastImage;width:mapViewport.contentWidth;height:mapViewport.contentHeight;source:page.frameUrl
                    fillMode:Image.PreserveAspectFit;cache:false;asynchronous:true
                    visible:!page.loading&&status===Image.Ready
                    onStatusChanged:if(status===Image.Error){page.playing=false;page.errorMessage=qsTr("Unable to display forecast image.")}
                }
                }
                BusyIndicator {anchors.centerIn:parent;size:BusyIndicatorSize.Large;running:page.loading||forecastImage.status===Image.Loading;visible:running}
            }
            Row {
                anchors.horizontalCenter:parent.horizontalCenter;spacing:Theme.paddingSmall;visible:page.frames.length>0
                Button {width:Theme.itemSizeMedium;text:"−";enabled:page.mapZoom>1;onClicked:page.mapZoom=Math.max(1,page.mapZoom-0.5)}
                Button {text:qsTr("Reset zoom");onClicked:{page.mapZoom=1;mapViewport.contentX=0;mapViewport.contentY=0}}
                Button {width:Theme.itemSizeMedium;text:"+";enabled:page.mapZoom<4;onClicked:page.mapZoom=Math.min(4,page.mapZoom+0.5)}
            }
            Slider {
                id:timeline;width:parent.width;visible:page.frames.length>1
                minimumValue:0;maximumValue:Math.max(1,page.frames.length-1);stepSize:1
                value:Math.max(0,page.frameIndex)
                label:page.frames[Math.round(value)]?"+"+page.frames[Math.round(value)].hour+" h":""
                onValueChanged:{
                    var n=Math.round(value)
                    if(page.frameIndex>=0&&n!==page.frameIndex&&n<page.frames.length){
                        page.playing=false;scrubTimer.pending=n;scrubTimer.restart()
                    }
                }
            }
            Row {
                x:Theme.horizontalPageMargin;width:parent.width-2*x;spacing:Theme.paddingSmall
                visible:page.frames.length>0
                Button {width:(parent.width-2*parent.spacing)/3;text:qsTr("Previous");enabled:page.frameIndex>0;onClicked:{page.playing=false;page.showFrame(page.frameIndex-1)}}
                Button {width:(parent.width-2*parent.spacing)/3;text:page.playing?qsTr("Pause"):qsTr("Play");enabled:page.playing||(page.frames.length>1&&!page.loading&&forecastImage.status===Image.Ready);onClicked:{if(page.playing)page.playing=false;else{if(page.frameIndex===page.frames.length-1)page.showFrame(0);page.playing=true}}}
                Button {width:(parent.width-2*parent.spacing)/3;text:qsTr("Next");enabled:page.frameIndex+1<page.frames.length;onClicked:{page.playing=false;page.showFrame(page.frameIndex+1)}}
            }
            BusyIndicator {anchors.horizontalCenter:parent.horizontalCenter;size:BusyIndicatorSize.Large;running:page.keyBusy||(page.loading&&page.frames.length===0);visible:running}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:page.errorMessage!=="";text:page.errorMessage;wrapMode:Text.WordWrap;color:Theme.highlightColor}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:qsTr("Powered by Met Office data. Forecast imagery, not observed radar.")}
        }
        VerticalScrollDecorator {}
    }
}
