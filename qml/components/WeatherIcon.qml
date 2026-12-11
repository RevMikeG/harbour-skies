import QtQuick 2.6
import Sailfish.Silica 1.0
ResumeCanvas {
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
        var c=getContext("2d");c.clearRect(0,0,width,height);c.save()
        var size=Math.min(width,height);c.translate((width-size)/2,(height-size)/2);c.scale(size/100,size/100)
        c.lineCap="round";c.lineJoin="round"
        function disk(x,y,r,col){c.fillStyle=col;c.beginPath();c.arc(x,y,r,0,2*Math.PI);c.fill()}
        function line(x,y,x2,y2,col,w){c.strokeStyle=col;c.lineWidth=w;c.beginPath();c.moveTo(x,y);c.lineTo(x2,y2);c.stroke()}
        function sun(x,y,r){
            if(night){
                c.fillStyle="#c9dff3";c.beginPath();c.arc(x,y,r,0.65,5.15);c.quadraticCurveTo(x-r*0.4,y+r*0.35,x+r*0.8,y+r*0.58);c.fill()
            }else{
                disk(x,y,r,"#ffc857")
                for(var i=0;i<8;i++){var a=i*Math.PI/4;line(x+(r+4)*Math.cos(a),y+(r+4)*Math.sin(a),x+(r+10)*Math.cos(a),y+(r+10)*Math.sin(a),"#ffc857",2.8)}
            }
        }
        function cloud(x,y,s,alpha){
            c.save();c.translate(x,y);c.scale(s,s);c.fillStyle=cloudColor;c.globalAlpha=alpha;c.beginPath()
            c.moveTo(24,65);c.bezierCurveTo(3,65,7,39,29,39);c.bezierCurveTo(33,12,69,18,73,40);c.bezierCurveTo(99,37,100,65,78,65);c.closePath();c.fill();c.restore()
        }
        function rain(n,heavy){
            for(var i=0;i<n;i++){var x=50+(i-(n-1)/2)*(n>3?13:20);line(x,72,x-5,heavy?94:86,"#70bfff",heavy?4.6:3.6)}
        }
        function drizzle(n){for(var i=0;i<n;i++){var x=50+(i-(n-1)/2)*15;disk(x,76,2.5,"#70bfff");disk(x-3,88,2,"#70bfff")}}
        function flake(x,y,r){for(var i=0;i<3;i++){var a=i*Math.PI/3;line(x-r*Math.cos(a),y-r*Math.sin(a),x+r*Math.cos(a),y+r*Math.sin(a),"#a8dbff",2.3)}}
        function snow(n){for(var i=0;i<n;i++)flake(50+(i-(n-1)/2)*19,80+(i%2)*8,6)}
        function hail(n){for(var i=0;i<n;i++){var x=50+(i-(n-1)/2)*17;c.strokeStyle="#bce7ff";c.lineWidth=3;c.beginPath();c.arc(x,80+(i%2)*7,4,0,2*Math.PI);c.stroke()}}
        function lightning(){c.fillStyle="#ffc857";c.beginPath();c.moveTo(53,61);c.lineTo(39,80);c.lineTo(51,80);c.lineTo(44,98);c.lineTo(69,72);c.lineTo(56,72);c.closePath();c.fill()}
        var known=[0,1,2,3,45,48,51,53,55,56,57,61,63,65,66,67,71,73,75,77,80,81,82,85,86,95,96,99,100,101]
        if(known.indexOf(code)<0){c.fillStyle=cloudColor;c.font="40px sans-serif";c.textAlign="center";c.fillText("?",50,63)}
        else if(code===0)sun(50,48,18)
        else if(code===1||code===2){sun(70,29,15);cloud(code===1?-2:0,code===1?15:6,code===1?0.76:0.92,0.88)}
        else if(code===3){cloud(20,0,0.72,0.5);cloud(0,8,0.97,0.9)}
        else if(code===45||code===48){cloud(5,-3,0.9,0.65);for(var f=0;f<3;f++)line(18+(f%2)*10,67+f*10,82-(f%2)*10,67+f*10,cloudColor,3);if(code===48)flake(83,87,5)}
        else{
            if([80,81,82,85,86].indexOf(code)>=0)sun(73,25,13)
            cloud(3,-4,0.94,0.9)
            if(code>=51&&code<=57){drizzle(code===51?2:code===55||code===57?4:3);if(code>=56)flake(82,87,5)}
            else if(code>=61&&code<=67){rain(code===61?2:code===65||code===67?4:3,code===65||code===67);if(code>=66)flake(85,85,5)}
            else if(code>=71&&code<=77||code===85||code===86){snow(code===71||code===77?2:code===75||code===86?4:3)}
            else if(code>=80&&code<=82)rain(code===80?2:code===82?4:3,code===82)
            else if(code===100){line(32,73,26,89,"#70bfff",3.5);flake(60,83,7);line(81,73,76,89,"#70bfff",3.5)}
            else if(code===101)hail(3)
            else if(code>=95&&code<=99){lightning();if(code>=96){disk(24,82,4,"#bce7ff");disk(80,88,4,"#bce7ff")}else{line(25,73,20,87,"#70bfff",3);line(80,73,75,87,"#70bfff",3)}}
        }
        c.restore()
    }
}
