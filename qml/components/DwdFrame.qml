import QtQuick 2.6
import "DwdForecast.js" as Dwd

// One independent texture. Never change the visible slot's source while
// the replacement is downloading.
Item {
    id:slot
    property string sourceUrl:""
    property string viewKey:""
    property var frameData:null
    readonly property int imageStatus:raster.status
    readonly property bool nativePalette:palette.status===ShaderEffect.Error
    function clear(){
        viewKey=""
        frameData=null
        sourceUrl=""
    }
    Image {
        id:raster
        anchors.fill:parent
        source:slot.sourceUrl
        cache:true;asynchronous:true;smooth:false
        visible:slot.nativePalette
    }
    ShaderEffect {
        id:palette
        anchors.fill:parent
        property variant source:raster
        visible:raster.status===Image.Ready&&!slot.nativePalette
        fragmentShader:Dwd.shader()
    }
}
