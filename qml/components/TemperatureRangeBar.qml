import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
    id:bar
    property var range:null
    Rectangle {
        anchors.fill:parent;radius:height/2
        color:Theme.secondaryColor;opacity:0.20
        visible:!!bar.range
    }
    Rectangle {
        visible:!!bar.range
        height:parent.height
        width:bar.range?Math.min(parent.width,Math.max(height,(bar.range.end-bar.range.start)*parent.width)):0
        x:bar.range?Math.min(parent.width-width,Math.max(0,bar.range.start*parent.width)):0
        radius:height/2;color:Theme.highlightColor
    }
    Label {
        anchors.centerIn:parent
        visible:!bar.range;text:"—";color:Theme.secondaryColor
        font.pixelSize:Theme.fontSizeExtraSmall
    }
}
