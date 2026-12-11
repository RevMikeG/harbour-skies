import QtQuick 2.6
import Sailfish.Silica 1.0
import "providers"
import "pages"
import "components"
import "components/Weather.js" as Weather
import "components/ForecastUI.js" as UI
import "components/Precipitation.js" as Precip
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
            id:skiesCover
            readonly property var nextWet:UI.nextPrecip(app.weather.hourly,Date.now())
            Column {
                anchors.top:parent.top
                anchors.topMargin:Theme.paddingMedium
                width: parent.width
                spacing: Theme.paddingSmall
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: app.weather.locationName; font.pixelSize: Theme.fontSizeSmall }
                Label {width:parent.width;visible:app.warnings.localWarnings.length>0;horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;text:app.warnings.localWarnings.length>0 && app.warnings.localWarnings[0] ? (app.warnings.fresh?"":qsTr("Last known: "))+app.warnings.localWarnings[0].level+qsTr(" warning") : "";color:Theme.highlightColor}
                WeatherIcon { anchors.horizontalCenter: parent.horizontalCenter; width: Math.min(parent.width*0.43,skiesCover.height*0.23); height: width; code: app.weather.current.weather_code; night: app.weather.current.is_day===0 }
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: app.weather.temp(app.weather.current.temperature_2m); font.pixelSize: Theme.fontSizeHuge }
                Label { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Weather.description(app.weather.current.weather_code); font.pixelSize: Theme.fontSizeExtraSmall; truncationMode: TruncationMode.Fade }
                Label {width:parent.width;visible:app.weather.daily.length>0;horizontalAlignment:Text.AlignHCenter;text:app.weather.daily.length?"H "+app.weather.temp(app.weather.daily[0].high)+"  L "+app.weather.temp(app.weather.daily[0].low):"";font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                Label {width:parent.width;visible:skiesCover.nextWet!==null;horizontalAlignment:Text.AlignHCenter;text:skiesCover.nextWet?qsTr("Precip. ")+Weather.clock(skiesCover.nextWet.displayTime||skiesCover.nextWet.time)+" · "+Precip.format(skiesCover.nextWet.precipitation):"";font.pixelSize:Theme.fontSizeExtraSmall;truncationMode:TruncationMode.Fade;color:Theme.secondaryColor}
            }
            CoverActionList { CoverAction { iconSource: "image://theme/icon-cover-refresh"; onTriggered: {app.weather.refresh();app.warnings.refresh()} } }
        }
    }
    Component.onCompleted: {weather.init();warnings.init()}
}
