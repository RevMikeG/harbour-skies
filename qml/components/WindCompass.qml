import QtQuick 2.6
import Sailfish.Silica 1.0
import "Weather.js" as Weather
Item {
    id:compass
    property var bearing:null
    property string speed:""
    readonly property bool known:typeof bearing==="number"&&isFinite(bearing)
    width:parent.width
    height:Theme.itemSizeHuge*1.65
    ResumeCanvas {
        id:dial;anchors.left:parent.left;anchors.verticalCenter:parent.verticalCenter;width:Math.min(parent.width*0.45,parent.height);height:width
        property var angle:compass.bearing
        property color ink:Theme.secondaryColor
        property color accent:Theme.highlightColor
        onAngleChanged:requestPaint();onInkChanged:requestPaint();onAccentChanged:requestPaint();onWidthChanged:requestPaint();onHeightChanged:requestPaint()
        onPaint:{
            var c=getContext("2d");c.clearRect(0,0,width,height);c.save();c.scale(width/100,height/100);c.translate(50,50)
            c.strokeStyle=ink;c.lineWidth=1;c.beginPath();c.arc(0,0,33,0,2*Math.PI);c.stroke()
            c.fillStyle=ink;c.font="10px sans-serif";c.textAlign="center";c.textBaseline="middle"
            c.fillText("N",0,-43);c.fillText("E",43,0);c.fillText("S",0,43);c.fillText("W",-43,0)
            for(var i=0;i<8;i++){var a=i*Math.PI/4;c.beginPath();c.moveTo(28*Math.sin(a),-28*Math.cos(a));c.lineTo(33*Math.sin(a),-33*Math.cos(a));c.stroke()}
            if(compass.known){
                c.rotate(angle*Math.PI/180);c.fillStyle=accent;c.beginPath();c.moveTo(0,-29);c.lineTo(-8,-12);c.lineTo(0,-16);c.lineTo(8,-12);c.closePath();c.fill()
                c.strokeStyle=accent;c.lineWidth=3;c.beginPath();c.moveTo(0,-15);c.lineTo(0,24);c.stroke()
            }else{c.fillText("—",0,0)}
            c.restore()
        }
    }
    Column {
        anchors.left:dial.right;anchors.leftMargin:Theme.paddingMedium;anchors.right:parent.right;anchors.verticalCenter:parent.verticalCenter;spacing:Theme.paddingSmall
        Label {width:parent.width;text:qsTr("Wind from ")+Weather.direction(compass.bearing);wrapMode:Text.WordWrap;color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeSmall}
        Label {width:parent.width;text:compass.speed;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeLarge}
        Label {width:parent.width;text:compass.known?Math.round((compass.bearing%360+360)%360)+"°":qsTr("Direction unavailable");color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeExtraSmall}
    }
}
