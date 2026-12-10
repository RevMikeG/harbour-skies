import QtQuick 2.6
import Sailfish.Silica 1.0
import "ForecastUI.js" as UI
Column {
    id:indicator
    property var uv:null
    readonly property var category:UI.uvCategory(uv)
    width:parent.width;spacing:Theme.paddingSmall
    Label {width:parent.width;text:indicator.category?qsTr("UV index: ")+Number(indicator.uv.toFixed(1))+" · "+indicator.category.label: qsTr("UV index unavailable");wrapMode:Text.WordWrap;color:Theme.primaryColor;font.pixelSize:Theme.fontSizeSmall}
    Row {
        width:parent.width;spacing:2;visible:indicator.category!==null
        Repeater {
            model:[{label:"0–2",c:"#4caf50",lo:0,hi:2},{label:"3–5",c:"#e4be3d",lo:3,hi:5},{label:"6–7",c:"#f09530",lo:6,hi:7},{label:"8–10",c:"#df4848",lo:8,hi:10},{label:"11+",c:"#a963ce",lo:11,hi:999}]
            delegate:Column {
                width:(indicator.width-8)/5;spacing:Theme.paddingSmall
                Rectangle {width:parent.width;height:Theme.paddingSmall;color:modelData.c;opacity:indicator.category&&Math.round(indicator.uv)>=modelData.lo&&Math.round(indicator.uv)<=modelData.hi?1:0.35}
                Label {anchors.horizontalCenter:parent.horizontalCenter;text:modelData.label;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
            }
        }
    }
}
