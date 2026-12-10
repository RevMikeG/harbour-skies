import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../components/Weather.js" as Weather
Page {
    id: page
    property var weather
    allowedOrientations: Orientation.All
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height + Theme.paddingLarge
        PullDownMenu {
            MenuItem { text: "About Skies"; onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml")) }
            MenuItem { text: "Refresh weather"; onClicked: weather.refresh() }
        }
        Column {
            id: content
            width: parent.width
            spacing: Theme.paddingMedium
            PageHeader { title: weather.locationName; description: "Skies" }
            BusyIndicator { anchors.horizontalCenter: parent.horizontalCenter; size: BusyIndicatorSize.Large; running: weather.loading; visible: running }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; visible: weather.errorMessage!==""; text: weather.errorMessage; wrapMode: Text.WordWrap; color: Theme.secondaryColor }
            Column {
                width: parent.width
                visible: weather.available
                spacing: Theme.paddingMedium
                Row {
                    x: Theme.horizontalPageMargin
                    width: parent.width-2*x
                    Column {
                        width: parent.width*0.64
                        Label { text: Weather.temperature(weather.current.temperature_2m); font.pixelSize: Theme.fontSizeHuge*1.5 }
                        Label { width: parent.width; text: Weather.description(weather.current.weather_code); wrapMode: Text.WordWrap; font.pixelSize: Theme.fontSizeLarge }
                        Label { text: "Feels like "+Weather.temperature(weather.current.apparent_temperature); color: Theme.secondaryColor }
                        Label { text: weather.daily.length ? "H: "+Weather.temperature(weather.daily[0].high)+"   L: "+Weather.temperature(weather.daily[0].low) : ""; color: Theme.secondaryColor }
                    }
                    WeatherIcon { width: parent.width*0.36; height: width; code: weather.current.weather_code; night: weather.current.is_day===0 }
                }
                SectionHeader { text: "Hourly forecast" }
                SilicaFlickable {
                    width: parent.width
                    height: hourlyRow.height+Theme.paddingMedium
                    contentWidth: hourlyRow.width+2*Theme.horizontalPageMargin
                    flickableDirection: Flickable.HorizontalFlick
                    clip: true
                    Row {
                        id: hourlyRow
                        x: Theme.horizontalPageMargin
                        spacing: Theme.paddingSmall
                        Repeater {
                            model: weather.hourly.slice(0,48)
                            delegate: Column {
                                width: Theme.itemSizeLarge*0.85
                                spacing: Theme.paddingSmall
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.clock(modelData.time); font.pixelSize: Theme.fontSizeExtraSmall }
                                WeatherIcon { anchors.horizontalCenter: parent.horizontalCenter; width: Theme.itemSizeSmall; height: width; code: modelData.code; night: modelData.night }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.temperature(modelData.temperature) }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.value(modelData.rain,"%"); color: Theme.highlightColor; font.pixelSize: Theme.fontSizeExtraSmall }
                            }
                        }
                    }
                    HorizontalScrollDecorator {}
                }
                SectionHeader { text: "Seven-day forecast" }
                Repeater {
                    model: weather.daily
                    delegate: Item {
                        width: parent.width
                        height: Theme.itemSizeMedium
                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.horizontalPageMargin
                            anchors.rightMargin: Theme.horizontalPageMargin
                            Label { width: parent.width*0.35; anchors.verticalCenter: parent.verticalCenter; text: index===0?"Today":Weather.dayName(modelData.date); font.pixelSize: Theme.fontSizeSmall }
                            WeatherIcon { width: Math.min(parent.width*0.18,parent.height); height: width; anchors.verticalCenter: parent.verticalCenter; code: modelData.code }
                            Label { width: parent.width*0.15; anchors.verticalCenter: parent.verticalCenter; text: Weather.temperature(modelData.low); color: Theme.secondaryColor; horizontalAlignment: Text.AlignHCenter }
                            Label { width: parent.width*0.15; anchors.verticalCenter: parent.verticalCenter; text: Weather.temperature(modelData.high); horizontalAlignment: Text.AlignHCenter }
                            Label { width: parent.width*0.17; anchors.verticalCenter: parent.verticalCenter; text: Weather.value(modelData.rain,"%"); color: Theme.highlightColor; horizontalAlignment: Text.AlignRight; font.pixelSize: Theme.fontSizeSmall }
                        }
                    }
                }
                SectionHeader { text: "Weather details" }
                DetailItem { label: "Wind"; value: Weather.direction(weather.current.wind_direction_10m)+" "+Weather.value(weather.current.wind_speed_10m," mph") }
                DetailItem { label: "Wind gusts"; value: Weather.value(weather.current.wind_gusts_10m," mph") }
                DetailItem { label: "Humidity"; value: Weather.value(weather.current.relative_humidity_2m,"%") }
                DetailItem { label: "Pressure"; value: Weather.value(weather.current.pressure_msl," hPa") }
                DetailItem { label: "Sunrise"; value: weather.daily.length?Weather.clock(weather.daily[0].sunrise):"—" }
                DetailItem { label: "Sunset"; value: weather.daily.length?Weather.clock(weather.daily[0].sunset):"—" }
                Label {
                    x: Theme.horizontalPageMargin; width: parent.width-2*x
                    text: "Met Office model via Open-Meteo\nRetrieved: "+weather.lastUpdated
                    color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeExtraSmall; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
                }
            }
        }
        VerticalScrollDecorator {}
    }
}
