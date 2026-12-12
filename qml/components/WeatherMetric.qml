import QtQuick 2.6
import Sailfish.Silica 1.0

Column {
    id:metric
    property string heading:""
    property string reading:""
    spacing:Theme.paddingSmall
    Rectangle {width:parent.width;height:1;color:Theme.secondaryColor;opacity:0.25}
    Label {width:parent.width;text:metric.heading;color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeExtraSmall;wrapMode:Text.WordWrap}
    Label {width:parent.width;text:metric.reading;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeMedium}
}
