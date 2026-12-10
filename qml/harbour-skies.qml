import QtQuick 2.6
import Sailfish.Silica 1.0
import "providers"
import "pages"
import "components"
import "components/Weather.js" as Weather
ApplicationWindow {
    id: app
    property QtObject weather: OpenMeteo {}
    property QtObject warnings: Warnings {
        weather:app.weather
        onOpenWarnings: {
            app.activate()
            pageStack.push(Qt.resolvedUrl("pages/WarningsPage.qml"),{weather:app.weather,warnings:app.warnings})
        }
    }
    initialPage: Component { ForecastPage { weather: app.weather; warnings: app.warnings } }
    cover: Component {
        CoverBackground {
            Column {
                anchors.centerIn: parent
                width: parent.width
                spacing: Theme.paddingSmall
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: app.weather.locationName; font.pixelSize: Theme.fontSizeSmall }
                Label {width:parent.width;visible:app.warnings.localWarnings.length>0;horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;text:(app.warnings.fresh?"":"Last known: ")+app.warnings.localWarnings[0].level+" warning";color:Theme.highlightColor}
                WeatherIcon { anchors.horizontalCenter: parent.horizontalCenter; width: parent.width*0.55; height: width; code: app.weather.current.weather_code; night: app.weather.current.is_day===0 }
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: app.weather.temp(app.weather.current.temperature_2m); font.pixelSize: Theme.fontSizeHuge }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Weather.description(app.weather.current.weather_code); font.pixelSize: Theme.fontSizeExtraSmall; truncationMode: TruncationMode.Fade }
            }
            CoverActionList { CoverAction { iconSource: "image://theme/icon-cover-refresh"; onTriggered: {app.weather.refresh();app.warnings.refresh()} } }
        }
    }
    Component.onCompleted: {weather.init();warnings.init()}
}
