import QtQuick 2.6
import Sailfish.Silica 1.0
Item {
    property string label
    property string value
    width: parent.width
    height: Math.max(Theme.itemSizeSmall, nameLabel.implicitHeight+Theme.paddingSmall, valueLabel.implicitHeight+Theme.paddingSmall)
    Label { id:nameLabel; x: Theme.horizontalPageMargin; width:parent.width*0.56-x; anchors.verticalCenter: parent.verticalCenter; text: label; wrapMode:Text.WordWrap; color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeSmall }
    Label { id:valueLabel; anchors.right: parent.right; anchors.rightMargin: Theme.horizontalPageMargin; width:parent.width*0.44-Theme.horizontalPageMargin; anchors.verticalCenter: parent.verticalCenter; horizontalAlignment:Text.AlignRight; text: value; wrapMode:Text.WordWrap; font.pixelSize: Theme.fontSizeSmall }
}
