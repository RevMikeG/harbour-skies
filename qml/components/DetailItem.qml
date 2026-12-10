import QtQuick 2.6
import Sailfish.Silica 1.0
Item {
    property string label
    property string value
    width: parent.width
    height: Theme.itemSizeSmall
    Label { x: Theme.horizontalPageMargin; anchors.verticalCenter: parent.verticalCenter; text: label; color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeSmall }
    Label { anchors.right: parent.right; anchors.rightMargin: Theme.horizontalPageMargin; anchors.verticalCenter: parent.verticalCenter; text: value; font.pixelSize: Theme.fontSizeSmall }
}
