import QtQuick 2.6
import Sailfish.Silica 1.0
Dialog {
    id:dialog
    property var radarPage
    onAccepted:{
        radarPage.playing=false
        radarPage.radarEnabled=radar.checked
        radarPage.showWarnings=warn.checked
        radarPage.showCoverage=coverage.checked
        radarPage.weather.put("radarOptIn",radar.checked)
        radarPage.weather.put("radarLayers",{warnings:warn.checked,coverage:coverage.checked})
        if(radar.checked)radarPage.refresh()
        else {radarPage.stopRequest();radarPage.errorMessage=""}
    }
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            DialogHeader {title: qsTr("Map layers");acceptText: qsTr("Apply")}
            TextSwitch {id:radar;text: qsTr("Rainfall radar");checked:radarPage.radarEnabled;description:qsTr("Historical observations from RainViewer. Personal / small-scale community testing only.")}
            TextSwitch {id:coverage;text: qsTr("Radar coverage mask");checked:radarPage.showCoverage;enabled:radar.checked;description: qsTr("Shade areas where radar coverage is unavailable.")}
            TextSwitch {id:warn;text: qsTr("UK weather warnings");checked:radarPage.showWarnings;description: qsTr("Met Office warning boundaries; may be stale or unavailable.")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:qsTr("Radar is not a prediction. The frame time is the composite generation time. Map requests send tile coordinates to OpenStreetMap and, when enabled, RainViewer. No Met Office key is sent to either service.")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"RainViewer";onClicked:Qt.openUrlExternally("https://www.rainviewer.com/")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("RainViewer terms");onClicked:Qt.openUrlExternally("https://www.rainviewer.com/api.html")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("OpenStreetMap copyright");onClicked:Qt.openUrlExternally("https://www.openstreetmap.org/copyright")}
        }
        VerticalScrollDecorator {}
    }
}
