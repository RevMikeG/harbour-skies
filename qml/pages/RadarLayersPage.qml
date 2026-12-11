import QtQuick 2.6
import Sailfish.Silica 1.0
Dialog {
    id:dialog
    property var radarPage
    onAccepted:radarPage.applyLayers(radar.checked,forecast.checked,warn.checked,coverage.checked)
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            DialogHeader {title: qsTr("Map layers");acceptText: qsTr("Apply")}
            TextSwitch {id:radar;text: qsTr("Rainfall radar");checked:radarPage.radarEnabled;description:qsTr("Historical rainfall observations from RainViewer.")}
            TextSwitch {id:coverage;text: qsTr("Radar coverage mask");checked:radarPage.showCoverage;enabled:radar.checked;description: qsTr("Shade areas where radar coverage is unavailable.")}
            TextSwitch {id:forecast;text:qsTr("Predicted precipitation");checked:radarPage.forecastEnabled;description:qsTr("Hourly ICON-EU model precipitation from DWD, up to 24 hours ahead in Europe.")}
            TextSwitch {id:warn;text: qsTr("UK weather warnings");checked:radarPage.showWarnings;description: qsTr("Met Office warning boundaries; may be stale or unavailable.")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:qsTr("Radar is not a prediction. The frame time is the composite generation time. Map requests send tile coordinates to OpenStreetMap and, when enabled, RainViewer. No Met Office key is sent to either service.")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:qsTr("Optional DWD forecasts send map bounds and forecast times directly to DWD. No API key is sent. Colours are adapted by Skies; outside the European model area data is unavailable.")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"DWD";onClicked:Qt.openUrlExternally("https://www.dwd.de/")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"RainViewer";onClicked:Qt.openUrlExternally("https://www.rainviewer.com/")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("RainViewer terms");onClicked:Qt.openUrlExternally("https://www.rainviewer.com/api.html")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("OpenStreetMap copyright");onClicked:Qt.openUrlExternally("https://www.openstreetmap.org/copyright")}
        }
        VerticalScrollDecorator {}
    }
}
