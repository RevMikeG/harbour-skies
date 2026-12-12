import QtQuick 2.6
import Sailfish.Silica 1.0
Page {
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height+Theme.paddingLarge
        Column {
            id: content
            width: parent.width
            spacing: Theme.paddingLarge
            PageHeader { title: qsTr("About Skies") }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Skies"; font.pixelSize: Theme.fontSizeHuge }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "1.4.0 · UI preview 1"; color: Theme.secondaryColor }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; wrapMode: Text.WordWrap; text: qsTr("Native weather for Sailfish OS.\n\nDeveloped by Mike Green.\nNo advertising or tracking.") }
            SectionHeader { text: qsTr("Weather data") }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; wrapMode: Text.WordWrap; font.pixelSize: Theme.fontSizeSmall; text: qsTr("Open-Meteo forecasts use automatically selected or user-selected models. Data via Open-Meteo (CC BY 4.0); UK Met Office model data (CC BY-SA 4.0) may be included. Automatic selection can blend models; see Open-Meteo for source credits. Powered by Met Office data. Direct forecasts and UK NSWWS warnings are supplied by Met Office DataHub, subject to its terms. Warning boundaries are compared with saved coordinates locally. Forecast values are estimates, not live observations.\n\nSkies is independent and not affiliated with the BBC or Met Office. Forecast coordinates are sent to the selected provider. Town search uses Open-Meteo/GeoNames; UK postcode search uses Postcodes.io. Optional GPS place naming sends the current, rounded coordinates to BigDataCloud only when explicitly enabled for a GPS fix. Met Office API keys use Sailfish Secrets. Existing local keys are migrated after secure storage succeeds.") }
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;text:qsTr("Maps © OpenStreetMap contributors. Weather data by RainViewer (optional observed radar).")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;text:qsTr("Optional precipitation forecasts: Deutscher Wetterdienst (DWD), ICON-EU. Colours adapted by Skies. Model estimates, not radar observations.")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"DWD";onClicked:Qt.openUrlExternally("https://www.dwd.de/")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"RainViewer";onClicked:Qt.openUrlExternally("https://www.rainviewer.com/")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"OpenStreetMap";onClicked:Qt.openUrlExternally("https://www.openstreetmap.org/copyright")}
            Button { anchors.horizontalCenter: parent.horizontalCenter; text: "Open-Meteo"; onClicked: Qt.openUrlExternally("https://open-meteo.com/") }
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("BigDataCloud privacy");onClicked:Qt.openUrlExternally("https://www.bigdatacloud.com/privacy")}
            Button { anchors.horizontalCenter: parent.horizontalCenter; text: "Met Office"; onClicked: Qt.openUrlExternally("https://www.metoffice.gov.uk/") }
            Button { anchors.horizontalCenter: parent.horizontalCenter; text: qsTr("Open-Meteo data licence"); onClicked: Qt.openUrlExternally("https://creativecommons.org/licenses/by/4.0/") }
            Button { anchors.horizontalCenter: parent.horizontalCenter; text: qsTr("Data licence"); onClicked: Qt.openUrlExternally("https://creativecommons.org/licenses/by-sa/4.0/") }
        }
        VerticalScrollDecorator {}
    }
}
