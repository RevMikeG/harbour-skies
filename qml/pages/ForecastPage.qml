import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../components/Weather.js" as Weather
import "../components/Precipitation.js" as Precip
Page {
    id: page
    property var weather
    property var warnings
    allowedOrientations: Orientation.All
    readonly property var amountHours:weather.hourly.slice(0,24)
    readonly property var amountSummary:Precip.summary(amountHours)
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height + Theme.paddingLarge
        PullDownMenu {
            MenuItem {text:"Weather map";onClicked:pageStack.push(Qt.resolvedUrl("RadarPage.qml"),{weather:page.weather,warnings:page.warnings})}
            MenuItem {text:"UK weather warnings";onClicked:pageStack.push(Qt.resolvedUrl("WarningsPage.qml"),{warnings:page.warnings,weather:page.weather})}
            MenuItem { text: "Settings"; onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"),{weather:weather}) }
            MenuItem { text: "Locations"; onClicked: pageStack.push(Qt.resolvedUrl("LocationsPage.qml"),{weather:weather}) }
            MenuItem { text: "About Skies"; onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml")) }
            MenuItem { text: "Refresh weather"; onClicked: {weather.refresh();warnings.refresh()} }
        }
        Column {
            id: content
            width: parent.width
            spacing: Theme.paddingMedium
            PageHeader { title: weather.locationName; description: weather.sourceLabel }
            Row {
                x:Theme.horizontalPageMargin; width:parent.width-2*x
                IconButton {icon.source:"image://theme/icon-m-back"; enabled:weather.locations.length>1; onClicked:weather.choose((weather.selected+weather.locations.length-1)%weather.locations.length)}
                Button {width:parent.width-2*Theme.itemSizeMedium; text:"Locations ("+(weather.selected+1)+"/"+weather.locations.length+")"; onClicked:pageStack.push(Qt.resolvedUrl("LocationsPage.qml"),{weather:weather})}
                IconButton {icon.source:"image://theme/icon-m-forward"; enabled:weather.locations.length>1; onClicked:weather.choose((weather.selected+1)%weather.locations.length)}
            }
            BackgroundItem {
                width:parent.width;height:Math.max(Theme.itemSizeMedium,warningLabel.implicitHeight+2*Theme.paddingMedium)
                onClicked:pageStack.push(Qt.resolvedUrl("WarningsPage.qml"),{warnings:page.warnings,weather:page.weather})
                Rectangle {x:Theme.horizontalPageMargin;width:Theme.paddingSmall;height:parent.height-2*Theme.paddingSmall;anchors.verticalCenter:parent.verticalCenter;radius:2;color:page.warnings.localWarnings.length?page.warnings.colour(page.warnings.localWarnings[0].level):Theme.secondaryColor}
                Label {id:warningLabel;x:Theme.horizontalPageMargin+2*Theme.paddingSmall;width:parent.width-x-Theme.horizontalPageMargin;anchors.verticalCenter:parent.verticalCenter;wrapMode:Text.WordWrap;textFormat:Text.PlainText;font.pixelSize:Theme.fontSizeSmall;text:page.warnings.localWarnings.length?(page.warnings.fresh?"":"Last known · ")+page.warnings.localWarnings[0].level+" warning · "+page.warnings.localWarnings.length+" for "+weather.locationName:page.warnings.stateText}
            }
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"Weather map";onClicked:pageStack.push(Qt.resolvedUrl("RadarPage.qml"),{weather:page.weather,warnings:page.warnings})}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.cached;wrapMode:Text.WordWrap;color:Theme.highlightColor;text:"Cached forecast — retrieved "+weather.lastUpdated}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.keyBusy||weather.keyError!=="";text:weather.keyBusy?"Accessing forecast key…":weather.keyError;wrapMode:Text.WordWrap;color:Theme.highlightColor}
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
                        Label { text: weather.temp(weather.current.temperature_2m); font.pixelSize: Theme.fontSizeHuge*1.5 }
                        Label { width: parent.width; text: Weather.description(weather.current.weather_code); wrapMode: Text.WordWrap; font.pixelSize: Theme.fontSizeLarge }
                        Label { text: "Feels like "+weather.temp(weather.current.apparent_temperature); color: Theme.secondaryColor }
                        Label { text: weather.daily.length ? "H: "+weather.temp(weather.daily[0].high)+"   L: "+weather.temp(weather.daily[0].low) : ""; color: Theme.secondaryColor }
                    }
                    WeatherIcon { width: parent.width*0.36; height: width; code: weather.current.weather_code; night: weather.current.is_day===0 }
                }
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:"Forecast estimate for "+Weather.clock(weather.current.displayTime||weather.current.time)+" "+weather.zone}
                SectionHeader { text: "Hourly forecast · "+weather.zone }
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
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.clock(modelData.displayTime||modelData.time); font.pixelSize: Theme.fontSizeExtraSmall }
                                WeatherIcon { anchors.horizontalCenter: parent.horizontalCenter; width: Theme.itemSizeSmall; height: width; code: modelData.code; night: modelData.night }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: weather.temp(modelData.temperature) }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.value(modelData.rain,"%"); color: Theme.highlightColor; font.pixelSize: Theme.fontSizeExtraSmall }
                                Label {anchors.horizontalCenter:parent.horizontalCenter;text:Precip.format(modelData.precipitation);font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                            }
                        }
                    }
                    HorizontalScrollDecorator {}
                }
                SectionHeader { text: "Next 24 hours · Temperature" }
                ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;hours:weather.hourly.slice(0,24)}
                SectionHeader { text: "Next 24 hours · Precipitation" }
                ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;mode:"amount";hours:page.amountHours}
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:page.amountSummary.count?Precip.format(page.amountSummary.total)+" total across "+page.amountSummary.count+" forecast hours"+(page.amountSummary.count<24?" (partial)":""):"Precipitation amount unavailable"}
                SectionHeader { text: weather.source==="metoffice"?"Daily forecast · UTC periods":"Daily forecast" }
                Row {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2*x
                    height: Math.max(minHeading.implicitHeight, maxHeading.implicitHeight, rainHeading.implicitHeight)
                    Item { width: parent.width*0.53; height: 1 }
                    Label { id: minHeading; width: parent.width*0.15; text: "Min"; horizontalAlignment: Text.AlignHCenter; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                    Label { id: maxHeading; width: parent.width*0.15; text: "Max"; horizontalAlignment: Text.AlignHCenter; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                    Label { id: rainHeading; width: parent.width*0.17; text: "Precip. %"; horizontalAlignment: Text.AlignRight; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; wrapMode: Text.WordWrap }
                }
                Repeater {
                    model: weather.daily
                    delegate: BackgroundItem {
                        onClicked: pageStack.push(Qt.resolvedUrl("DayPage.qml"),{weather:weather,day:modelData})
                        width: parent.width
                        height: Theme.itemSizeMedium
                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.horizontalPageMargin
                            anchors.rightMargin: Theme.horizontalPageMargin
                            Label { width: parent.width*0.35; anchors.verticalCenter: parent.verticalCenter; text: Weather.dayName(modelData.date); font.pixelSize: Theme.fontSizeSmall }
                            Item {
                                width: parent.width*0.18
                                height: parent.height
                                WeatherIcon { width: Math.min(parent.width,parent.height); height: width; anchors.centerIn: parent; code: modelData.code }
                            }
                            Label { width: parent.width*0.15; anchors.verticalCenter: parent.verticalCenter; text: weather.temp(modelData.low); color: Theme.secondaryColor; horizontalAlignment: Text.AlignHCenter }
                            Label { width: parent.width*0.15; anchors.verticalCenter: parent.verticalCenter; text: weather.temp(modelData.high); horizontalAlignment: Text.AlignHCenter }
                            Label { width: parent.width*0.17; anchors.verticalCenter: parent.verticalCenter; text: Weather.value(modelData.rain,"%"); color: Theme.highlightColor; horizontalAlignment: Text.AlignRight; font.pixelSize: Theme.fontSizeSmall }
                        }
                    }
                }
                SectionHeader { text: "Weather details" }
                DetailItem { label: "Wind"; value: Weather.direction(weather.current.wind_direction_10m)+" "+weather.wind(weather.current.wind_speed_10m) }
                DetailItem { label: "Wind gusts"; value: weather.wind(weather.current.wind_gusts_10m) }
                DetailItem { label: "Humidity"; value: Weather.value(weather.current.relative_humidity_2m,"%") }
                DetailItem { label: "Pressure"; value: Weather.value(weather.current.pressure_msl," hPa") }
                DetailItem { label: "Visibility"; value: weather.distance(weather.current.visibility) }
                DetailItem { label: "UV index"; value: Weather.value(weather.current.uv,"") }
                DetailItem { label: "Sunrise"; value: weather.sunTime(weather.daily[0],"sunrise") }
                DetailItem { label: "Sunset"; value: weather.sunTime(weather.daily[0],"sunset") }
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.source==="metoffice";text:"Sunrise and sunset are calculated for the selected location (approximate).";wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                Label {
                    x: Theme.horizontalPageMargin; width: parent.width-2*x
                    text: (weather.source==="metoffice"?"Powered by Met Office data":weather.sourceLabel)+"\nForecast estimate · Retrieved: "+weather.lastUpdated
                    color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeExtraSmall; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
                }
            }
        }
        VerticalScrollDecorator {}
    }
}
