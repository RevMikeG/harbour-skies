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
            PageHeader { title: "About Skies" }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Skies"; font.pixelSize: Theme.fontSizeHuge }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "0.4.0 · Alpha 4 (build 2)"; color: Theme.secondaryColor }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; wrapMode: Text.WordWrap; text: "Native weather for Sailfish OS.\n\nDeveloped by Mike Green.\nNo advertising or tracking." }
            SectionHeader { text: "Weather data" }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; wrapMode: Text.WordWrap; font.pixelSize: Theme.fontSizeSmall; text: "Contains Met Office model data, licensed under CC BY-SA 4.0, provided and processed by Open-Meteo. Direct forecasts and UK NSWWS warnings are supplied by Met Office DataHub, subject to its terms. Warning boundaries are compared with saved coordinates locally. Forecast values are estimates, not live observations.\n\nSkies is independent and not affiliated with the BBC or Met Office. Forecast coordinates are sent to the selected provider. Town search uses Open-Meteo/GeoNames; UK postcode search uses Postcodes.io. Met Office API keys are stored locally in app-private storage, not encrypted." }
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;text:"Maps © OpenStreetMap contributors. Optional observed radar by RainViewer, for personal and small-scale community testing. Public distribution permission to be reviewed."}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"RainViewer";onClicked:Qt.openUrlExternally("https://www.rainviewer.com/")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"OpenStreetMap";onClicked:Qt.openUrlExternally("https://www.openstreetmap.org/copyright")}
            Button { anchors.horizontalCenter: parent.horizontalCenter; text: "Open-Meteo"; onClicked: Qt.openUrlExternally("https://open-meteo.com/") }
            Button { anchors.horizontalCenter: parent.horizontalCenter; text: "Met Office"; onClicked: Qt.openUrlExternally("https://www.metoffice.gov.uk/") }
            Button { anchors.horizontalCenter: parent.horizontalCenter; text: "Data licence"; onClicked: Qt.openUrlExternally("https://creativecommons.org/licenses/by-sa/4.0/") }
        }
        VerticalScrollDecorator {}
    }
}
