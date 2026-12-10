import QtQuick 2.6
import Sailfish.Silica 1.0
Canvas {
    id: graph
    property var hours:[]
    property string mode:"temperature"
    property color lineColor: Theme.highlightColor
    property color rainColor: "#70bfff"
    property color axisColor: Theme.secondaryColor
    onHoursChanged:requestPaint()
    onModeChanged:requestPaint()
    onLineColorChanged:requestPaint()
    onAxisColorChanged:requestPaint()
    onWidthChanged:requestPaint()
    onHeightChanged:requestPaint()
    onPaint:{
        var c=getContext("2d"); c.clearRect(0,0,width,height)
        if(hours.length<1)return
        var vals=[], lo=Infinity, hi=-Infinity
        for(var i=0;i<hours.length;i++){
            var v=mode==="rain"?hours[i].rain:hours[i].temperature
            vals.push(v)
            if(typeof v==="number" && isFinite(v)){lo=Math.min(lo,v);hi=Math.max(hi,v)}
        }
        if(!isFinite(lo))return
        if(mode==="rain"){lo=0;hi=100}
        if(hi===lo){hi+=1;lo-=1}
        var pad=6, step=(width-2*pad)/Math.max(1,vals.length-1), h=height-2*pad
        c.strokeStyle=axisColor;c.lineWidth=1;c.beginPath();c.moveTo(pad,height-pad);c.lineTo(width-pad,height-pad);c.stroke()
        c.strokeStyle=lineColor;c.lineWidth=3;c.beginPath();var started=false
        for(var j=0;j<vals.length;j++){
            var n=vals[j]
            if(typeof n!=="number"||!isFinite(n)){started=false;continue}
            var x=pad+j*step,y=pad+(hi-n)/(hi-lo)*h
            if(mode==="rain"){c.fillStyle=rainColor;c.fillRect(x-Math.max(1,step*0.3),y,Math.max(2,step*0.6),height-pad-y)}
            else if(!started){c.moveTo(x,y);started=true}else c.lineTo(x,y)
        }
        if(mode!=="rain")c.stroke()
    }
}
