import QtQuick 2.6
import Sailfish.Silica 1.0
import "LocationSwipe.js" as Swipe

MouseArea {
    id:gesture
    property int selectedIndex:-1
    property int locationCount:0
    property bool tapEnabled:false
    property real startX:0
    property real startY:0
    property int startIndex:-1
    property int startCount:0
    signal locationRequested(int index)
    signal locationListRequested()
    enabled:locationCount>1||tapEnabled
    preventStealing:false
    onPressed:{
        startX=mouse.x;startY=mouse.y
        startIndex=selectedIndex;startCount=locationCount
    }
    onReleased:{
        if(startIndex!==selectedIndex||startCount!==locationCount)return
        var dx=mouse.x-startX,dy=mouse.y-startY
        var next=Swipe.target(selectedIndex,locationCount,dx,dy,Theme.itemSizeSmall)
        if(next>=0)locationRequested(next)
        else if(tapEnabled&&Math.abs(dx)<Theme.paddingLarge&&Math.abs(dy)<Theme.paddingLarge)
            locationListRequested()
    }
}
