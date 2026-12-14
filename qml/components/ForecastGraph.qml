import QtQuick 2.6
import Sailfish.Silica 1.0
import "GraphScale.js" as Scale
import "ForecastUI.js" as UI
ResumeCanvas {
    id: graph
    property var hours:[]
    property string mode:"temperature"
    property string temperatureUnit:"C"
    property string zone:""
    property color lineColor: Theme.highlightColor
    property color rainColor: Theme.highlightColor
    property color axisColor: Theme.secondaryColor
    property real labelSize: Theme.fontSizeExtraSmall
    property int selectedIndex:-1
    property var hitPositions:[]
    onSelectedIndexChanged:requestPaint()
    onHoursChanged:{selectedIndex=-1;hitPositions=[];requestPaint()}
    onModeChanged:requestPaint()
    onTemperatureUnitChanged:requestPaint()
    onZoneChanged:requestPaint()
    onLineColorChanged:requestPaint()
    onRainColorChanged:requestPaint()
    onAxisColorChanged:requestPaint()
    onLabelSizeChanged:requestPaint()
    onWidthChanged:requestPaint()
    onHeightChanged:requestPaint()
    onPaint:{
        var c=getContext("2d"); c.clearRect(0,0,width,height)
        c.font=Math.round(labelSize)+"px sans-serif"
        c.fillStyle=axisColor; c.textBaseline="middle"
        var vals=[], validCount=0
        for(var i=0;i<hours.length;i++){
            var v=mode==="rain"?hours[i].rain:mode==="amount"?hours[i].precipitation:hours[i].temperature
            if(typeof v==="number"&&isFinite(v)){
                if(mode==="temperature"&&temperatureUnit==="F")v=v*1.8+32
                if(mode==="rain")v=Math.max(0,Math.min(100,v))
                if(mode==="amount"&&v<0){vals.push(null);continue}
                validCount++
            }else v=null
            vals.push(v)
        }
        if(!validCount){
            c.textAlign="center";c.fillText(qsTr("No forecast data"),width/2,height/2);return
        }
        var scale=Scale.graphScale(vals,mode),lo=scale.low,hi=scale.high
        var suffix=mode==="rain"?"%":mode==="amount"?" mm":"°"+temperatureUnit
        var longest=Math.max(c.measureText(lo+suffix).width,c.measureText(hi+suffix).width)
        var left=longest+labelSize*0.6, right=width-labelSize*0.6
        var top=labelSize*2.0, bottom=height-labelSize*2.8
        if(right-left<20||bottom-top<20)return
        var plotWidth=right-left, plotHeight=bottom-top
        var first=hours[0].epoch,last=hours[hours.length-1].epoch
        var useEpoch=typeof first==="number"&&typeof last==="number"&&last>first
        function xAt(i){
            if(hours.length===1)return (left+right)/2
            var t=hours[i].epoch
            var ratio=useEpoch&&typeof t==="number"?(t-first)/(last-first):i/(hours.length-1)
            return left+plotWidth*Math.max(0,Math.min(1,ratio))
        }
        function yAt(n){return top+(hi-n)/(hi-lo)*plotHeight}
        var points=[]
        for(var q=0;q<vals.length;q++)points.push(vals[q]===null?null:xAt(q))
        hitPositions=points
        c.fillStyle=axisColor;c.textAlign="center"
        if(selectedIndex>=0 && selectedIndex<vals.length && vals[selectedIndex]!==null){
            var selectedTime=hours[selectedIndex].displayTime||hours[selectedIndex].time||""
            c.fillText(selectedTime.substring(8,10)+"/"+selectedTime.substring(5,7)+" "+selectedTime.substring(11,16)+" · "+vals[selectedIndex].toFixed(1)+suffix,width/2,labelSize*0.75)
        }else c.fillText(qsTr("Tap a point for details"),width/2,labelSize*0.75)
        // Horizontal grid lines and value axis.
        for(var tick=lo;tick<=hi+0.00001;tick+=scale.step){
            var y=yAt(tick)
            c.strokeStyle=axisColor;c.globalAlpha=0.25;c.lineWidth=1
            c.beginPath();c.moveTo(left,y);c.lineTo(right,y);c.stroke()
            c.globalAlpha=1;c.fillStyle=axisColor;c.textAlign="right"
            c.fillText((mode==="amount"?Number(tick.toFixed(1)):Math.round(tick))+suffix,left-labelSize*0.3,y)
        }
        c.strokeStyle=axisColor;c.lineWidth=1;c.beginPath();c.moveTo(left,top);c.lineTo(left,bottom);c.lineTo(right,bottom);c.stroke()
        // Label actual forecast hours, with day/month below each tick.
        var maxTicks=Math.max(2,Math.min(5,Math.floor(plotWidth/(labelSize*4.2))+1))
        var tickCount=Math.min(hours.length,maxTicks)
        for(var k=0;k<tickCount;k++){
            var idx=tickCount===1?0:Math.round(k*(hours.length-1)/(tickCount-1))
            var x=xAt(idx),time=hours[idx].displayTime||hours[idx].time||""
            c.strokeStyle=axisColor;c.globalAlpha=0.15;c.beginPath();c.moveTo(x,top);c.lineTo(x,bottom);c.stroke();c.globalAlpha=1
            c.fillStyle=axisColor;c.textAlign="center"
            var tx=Math.max(left+labelSize*1.3,Math.min(right-labelSize*1.3,x))
            c.fillText(time.substring(11,16),tx,bottom+labelSize*0.85)
            c.fillText(time.substring(8,10)+"/"+time.substring(5,7),tx,bottom+labelSize*1.9)
        }
        // Draw inside the chart bounds; no invented values across missing data.
        c.save();c.beginPath();c.rect(left,top,plotWidth,plotHeight);c.clip()
        c.strokeStyle=lineColor;c.fillStyle=lineColor;c.lineWidth=Math.max(2,labelSize*0.13)
        c.beginPath();var started=false
        for(var j=0;j<vals.length;j++){
            if(vals[j]===null){started=false;continue}
            var px=xAt(j),py=yAt(vals[j])
            if(mode==="rain"||mode==="amount"){
                var bar=Math.max(2,Math.min(labelSize*0.65,plotWidth/Math.max(1,vals.length)*0.65))
                c.fillStyle=rainColor;c.fillRect(px-bar/2,py,bar,bottom-py)
            }else if(!started){c.moveTo(px,py);started=true}else c.lineTo(px,py)
        }
        if(mode==="temperature"){
            c.stroke()
            for(var n=0;n<vals.length;n++)if(vals[n]!==null){
                c.beginPath();c.arc(xAt(n),yAt(vals[n]),Math.max(2,labelSize*0.105),0,2*Math.PI);c.fill()
            }
        }
        if(selectedIndex>=0&&selectedIndex<vals.length&&vals[selectedIndex]!==null){
            var sx=xAt(selectedIndex),sy=yAt(vals[selectedIndex])
            c.strokeStyle=axisColor;c.lineWidth=1;c.beginPath();c.moveTo(sx,top);c.lineTo(sx,bottom);c.stroke()
            c.fillStyle=lineColor;c.beginPath();c.arc(sx,sy,Math.max(4,labelSize*0.25),0,2*Math.PI);c.fill()
        }
        c.restore()
    }
    MouseArea {
        anchors.fill:parent
        onClicked:graph.selectedIndex=UI.nearest(graph.hitPositions,mouse.x)
    }
}
