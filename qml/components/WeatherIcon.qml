import QtQuick 2.6
import Sailfish.Silica 1.0
Canvas {
    id: icon
    property var code: null
    property bool night: false
    property color cloudColor: Theme.primaryColor
    onCodeChanged: requestPaint()
    onNightChanged: requestPaint()
    onCloudColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onPaint: {
        var c = getContext("2d")
        c.clearRect(0,0,width,height)
        c.save()
        c.scale(width/100,height/100)
        function disk(x,y,r,color) { c.fillStyle=color; c.beginPath(); c.arc(x,y,r,0,Math.PI*2); c.fill() }
        function sun(x,y) {
            if (night) {
                c.fillStyle="#c9dff3"; c.beginPath(); c.arc(x,y,19,0.65,5.15); c.quadraticCurveTo(x-8,y+7,x+15,y+11); c.fill()
            } else {
                disk(x,y,16,"#ffc857")
                c.strokeStyle="#ffc857"; c.lineWidth=3; c.lineCap="round"
                for(var i=0;i<8;i++){ var a=i*Math.PI/4; c.beginPath(); c.moveTo(x+21*Math.cos(a),y+21*Math.sin(a)); c.lineTo(x+27*Math.cos(a),y+27*Math.sin(a)); c.stroke() }
            }
        }
        function cloud() {
            c.fillStyle=cloudColor; c.globalAlpha=0.85; c.beginPath()
            c.moveTo(24,65); c.bezierCurveTo(3,65,7,39,29,39); c.bezierCurveTo(33,12,69,18,73,40); c.bezierCurveTo(99,37,100,65,78,65); c.closePath(); c.fill(); c.globalAlpha=1
        }
        if(code === null || code === undefined) {
            c.fillStyle=cloudColor; c.font="40px sans-serif"; c.fillText("?",38,63)
        } else if(code<=1) sun(50,48)
        else {
            if(code===2) sun(70,29)
            cloud()
            if(code===45 || code===48) {
                c.strokeStyle=cloudColor; c.lineWidth=3
                for(var f=0;f<3;f++){ c.beginPath(); c.moveTo(22,73+f*7); c.lineTo(80,73+f*7); c.stroke() }
            } else if((code>=71 && code<=77)||code===85||code===86||code===101) {
                for(var s=0;s<3;s++) disk(30+s*20,80,4,"#a8dbff")
            } else if(code>=95 && code<=99) {
                c.fillStyle="#ffc857"; c.beginPath(); c.moveTo(51,59); c.lineTo(38,80); c.lineTo(50,80); c.lineTo(43,98); c.lineTo(67,72); c.lineTo(54,72); c.closePath(); c.fill()
            } else if(code>=51) {
                c.strokeStyle="#70bfff"; c.lineWidth=4; c.lineCap="round"
                for(var r=0;r<3;r++){ c.beginPath(); c.moveTo(31+r*20,73); c.lineTo(25+r*20,88); c.stroke() }
            }
        }
        c.restore()
    }
}
