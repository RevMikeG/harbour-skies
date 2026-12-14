import QtQuick 2.6
import Sailfish.Silica 1.0
Page {
    id:page
    property var warnings
    property var weather
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        PullDownMenu {
            MenuItem {text: qsTr("Warning settings");onClicked:pageStack.push(Qt.resolvedUrl("WarningsSettingsPage.qml"),{warnings:page.warnings})}
            MenuItem {text: qsTr("Refresh warnings");enabled:page.warnings.configured;onClicked:page.warnings.refresh()}
        }
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            PageHeader {title: qsTr("UK weather warnings");description:weather.locationName}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;text:warnings.stateText}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;visible:warnings.errorMessage!=="";text:warnings.errorMessage;color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeSmall}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;visible:warnings.checkedAt>0;text:(warnings.fresh?qsTr("Checked: "):qsTr("Last checked (may be stale): "))+warnings.dateTime(warnings.checkedAt);color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeSmall}
            Button {anchors.horizontalCenter:parent.horizontalCenter;visible:!warnings.configured;text: qsTr("Set up warnings");onClicked:pageStack.push(Qt.resolvedUrl("WarningsSettingsPage.qml"),{warnings:page.warnings})}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:warnings.notificationsEnabled?qsTr("Notifications: ")+(warnings.allLocations?qsTr("all saved locations"):qsTr("selected location"))+" · "+warnings.minimumLevel+qsTr(" and above"):qsTr("Notifications off")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;color:Theme.secondaryColor;visible:warnings.alertError!=="";text:warnings.alertError}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("Warning settings");visible:warnings.configured;onClicked:pageStack.push(Qt.resolvedUrl("WarningsSettingsPage.qml"),{warnings:page.warnings})}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:warnings.keyBusy||warnings.keyError!=="";text:warnings.keyBusy?qsTr("Accessing warnings key…"):warnings.keyError;wrapMode:Text.WordWrap;color:Theme.highlightColor}
            BusyIndicator {anchors.horizontalCenter:parent.horizontalCenter;running:warnings.loading;visible:running;size:BusyIndicatorSize.Medium}
            ViewPlaceholder {
                width:parent.width;height:enabled?Theme.itemSizeHuge*2:0
                enabled:warnings.configured&&warnings.fresh&&!warnings.loading&&warnings.localWarnings.length===0
                text:qsTr("No matching UK warnings")
            }
            Repeater {
                model:warnings.localWarnings
                delegate:BackgroundItem {
                    width:parent.width;height:warningContent.height+2*Theme.paddingMedium
                    onClicked:pageStack.push(Qt.resolvedUrl("WarningDetailPage.qml"),{warnings:page.warnings,warning:modelData})
                    Rectangle {x:Theme.horizontalPageMargin;width:Theme.paddingSmall;height:parent.height-2*Theme.paddingMedium;anchors.verticalCenter:parent.verticalCenter;color:warnings.colour(modelData.level);radius:2}
                    Column {
                        id:warningContent;x:Theme.horizontalPageMargin+2*Theme.paddingSmall;width:parent.width-x-Theme.horizontalPageMargin;anchors.verticalCenter:parent.verticalCenter;spacing:Theme.paddingSmall
                        Label {width:parent.width;text:modelData.level+" · "+modelData.types;wrapMode:Text.WordWrap;textFormat:Text.PlainText;font.pixelSize:Theme.fontSizeSmall;color:Theme.highlightColor}
                        Label {width:parent.width;text:modelData.headline;wrapMode:Text.WordWrap;textFormat:Text.PlainText}
                        Label {width:parent.width;text:(modelData.from>warnings.now?qsTr("Starts: "):qsTr("Valid until: "))+warnings.dateTime(modelData.from>warnings.now?modelData.from:modelData.to);font.pixelSize:Theme.fontSizeExtraSmall;wrapMode:Text.WordWrap;color:Theme.secondaryColor}
                    }
                }
            }
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:qsTr("Powered by Met Office data. Official NSWWS warnings cover the UK only. Skies checks the selected point against warning boundaries. No match is not a guarantee of safe weather. Notifications require Skies to remain running; delivery during suspend is not guaranteed.")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("Official warning website");onClicked:Qt.openUrlExternally("https://weather.metoffice.gov.uk/warnings-and-advice/uk-warnings")}
        }
        VerticalScrollDecorator {}
    }
}
