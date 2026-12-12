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
    function selectLocation(index){
        if(index<0||index>=weather.locations.length||index===weather.selected)return
        locationTransition.stop()
        weather.choose(index)
        conditions.opacity=0.65
        locationTransition.restart()
    }
    function openLocations(){pageStack.push(Qt.resolvedUrl("LocationsPage.qml"),{weather:weather})}
    NumberAnimation {id:locationTransition;target:conditions;property:"opacity";to:1;duration:180;easing.type:Easing.OutQuad}
    SilicaFlickable {
        id:forecastFlick
        anchors.fill: parent
        flickableDirection:Flickable.VerticalFlick
        contentHeight: content.height + Theme.paddingLarge
        PullDownMenu {
            MenuItem {text: qsTr("Weather map");onClicked:pageStack.push(Qt.resolvedUrl("RadarPage.qml"),{weather:page.weather,warnings:page.warnings})}
            MenuItem {text: qsTr("UK weather warnings");onClicked:pageStack.push(Qt.resolvedUrl("WarningsPage.qml"),{warnings:page.warnings,weather:page.weather})}
            MenuItem { text: qsTr("Settings"); onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"),{weather:weather}) }
            MenuItem { text: qsTr("Locations"); onClicked: pageStack.push(Qt.resolvedUrl("LocationsPage.qml"),{weather:weather}) }
            MenuItem { text: qsTr("Refresh weather"); onClicked: {weather.refresh();warnings.refresh()} }
        }
        Column {
            id: content
            width: parent.width
            spacing: Theme.paddingMedium
            Item {
                width:parent.width;height:placeHeader.height
                PageHeader {id:placeHeader;width:parent.width;title:weather.locationName;description:weather.sourceLabel}
                LocationSwipeArea {
                    anchors.fill:parent;anchors.leftMargin:Theme.paddingLarge;anchors.rightMargin:Theme.paddingLarge
                    selectedIndex:weather.selected;locationCount:weather.locations.length;tapEnabled:true
                    onLocationRequested:page.selectLocation(index)
                    onLocationListRequested:page.openLocations()
                }
            }
            Item {
                width:parent.width
                visible:weather.locations.length>1
                height:visible?Math.max(Theme.itemSizeSmall/2,locationDots.height+2*Theme.paddingSmall):0
                Row {
                    id:locationDots
                    anchors.centerIn:parent
                    spacing:Math.min(Theme.paddingSmall,(parent.width-2*Theme.paddingLarge)/(2*Math.max(1,weather.locations.length)))
                    Repeater {
                        model:weather.locations.length
                        delegate:Rectangle {
                            width:Math.min(Theme.paddingMedium,(locationDots.parent.width-2*Theme.paddingLarge)/(2*Math.max(1,weather.locations.length)))
                            height:width;radius:width/2
                            color:index===weather.selected?Theme.highlightColor:Theme.secondaryColor
                            opacity:index===weather.selected?1:0.45
                        }
                    }
                }
                LocationSwipeArea {
                    anchors.fill:parent;anchors.leftMargin:Theme.paddingLarge;anchors.rightMargin:Theme.paddingLarge
                    selectedIndex:weather.selected;locationCount:weather.locations.length;tapEnabled:true
                    onLocationRequested:page.selectLocation(index)
                    onLocationListRequested:page.openLocations()
                }
            }
            Label {
                x:Theme.horizontalPageMargin;width:parent.width-2*x
                visible:weather.locations.length>1
                text:qsTr("Swipe to change location · %1 of %2").arg(weather.selected+1).arg(weather.locations.length)
                horizontalAlignment:Text.AlignHCenter;wrapMode:Text.WordWrap
                font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor
            }
            BackgroundItem {
                visible:page.warnings.showBanner
                width:parent.width;height:visible?Math.max(Theme.itemSizeMedium,warningLabel.implicitHeight+2*Theme.paddingMedium):0
                onClicked:pageStack.push(Qt.resolvedUrl("WarningsPage.qml"),{warnings:page.warnings,weather:page.weather})
                Rectangle {x:Theme.horizontalPageMargin;width:Theme.paddingSmall;height:parent.height-2*Theme.paddingSmall;anchors.verticalCenter:parent.verticalCenter;radius:2;color:page.warnings.localWarnings.length?page.warnings.colour(page.warnings.localWarnings[0].level):Theme.secondaryColor}
                Label {id:warningLabel;x:Theme.horizontalPageMargin+2*Theme.paddingSmall;width:parent.width-x-Theme.horizontalPageMargin;anchors.verticalCenter:parent.verticalCenter;wrapMode:Text.WordWrap;textFormat:Text.PlainText;font.pixelSize:Theme.fontSizeSmall;text:page.warnings.localWarnings.length?(page.warnings.fresh?"":qsTr("Last known · "))+page.warnings.localWarnings[0].level+qsTr(" warning · ")+page.warnings.localWarnings.length+qsTr(" for ")+weather.locationName:page.warnings.stateText}
            }
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("Weather map");onClicked:pageStack.push(Qt.resolvedUrl("RadarPage.qml"),{weather:page.weather,warnings:page.warnings})}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.cached;wrapMode:Text.WordWrap;color:Theme.highlightColor;text:qsTr("Cached forecast — retrieved ")+weather.lastUpdated}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.keyBusy||weather.keyError!=="";text:weather.keyBusy?qsTr("Accessing forecast key…"):weather.keyError;wrapMode:Text.WordWrap;color:Theme.highlightColor}
            BusyIndicator { anchors.horizontalCenter: parent.horizontalCenter; size: BusyIndicatorSize.Large; running: weather.loading; visible: running }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; visible: weather.errorMessage!==""; text: weather.errorMessage; wrapMode: Text.WordWrap; color: Theme.secondaryColor }
            Column {
                width: parent.width
                visible: weather.available
                spacing: Theme.paddingMedium
                Item {
                    id:conditions
                    x:Theme.horizontalPageMargin
                    width:parent.width-2*x
                    height:conditionsRow.height
                    Row {
                    id:conditionsRow
                    width:parent.width
                    Column {
                        width: parent.width*0.64
                        Label { text: weather.temp(weather.current.temperature_2m); font.pixelSize: Theme.fontSizeHuge*1.5 }
                        Label { width: parent.width; text: Weather.description(weather.current.weather_code); wrapMode: Text.WordWrap; font.pixelSize: Theme.fontSizeLarge }
                        Label { text: qsTr("Feels like ")+weather.temp(weather.current.apparent_temperature); color: Theme.secondaryColor }
                        Label { text: weather.daily.length ? "H: "+weather.temp(weather.daily[0].high)+"   L: "+weather.temp(weather.daily[0].low) : ""; color: Theme.secondaryColor }
                    }
                    WeatherIcon { width: parent.width*0.36; height: width; code: weather.current.weather_code; night: weather.current.is_day===0 }
                    }
                    LocationSwipeArea {
                        anchors.fill:parent
                        selectedIndex:weather.selected;locationCount:weather.locations.length
                        onLocationRequested:page.selectLocation(index)
                    }
                }
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:qsTr("Forecast estimate for ")+Weather.clock(weather.current.displayTime||weather.current.time)+" "+weather.zone}
                SectionHeader { text: qsTr("Hourly forecast · ")+weather.zone }
                SilicaFlickable {
                    id:hourlyFlick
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
                                width: Theme.itemSizeLarge
                                spacing: Theme.paddingSmall
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.clock(modelData.displayTime||modelData.time); font.pixelSize: Theme.fontSizeExtraSmall }
                                WeatherIcon { anchors.horizontalCenter: parent.horizontalCenter; width: Theme.itemSizeSmall; height: width; code: modelData.code; night: modelData.night }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: weather.temp(modelData.temperature) }
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.value(modelData.rain,"%"); color: Theme.highlightColor; font.pixelSize: Theme.fontSizeExtraSmall }
                                Label {anchors.horizontalCenter:parent.horizontalCenter;text:Precip.format(modelData.precipitation);font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                                Label {width:parent.width;horizontalAlignment:Text.AlignHCenter;text:weather.wind(modelData.wind);font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                                Row {
                                    anchors.horizontalCenter:parent.horizontalCenter
                                    spacing:Theme.paddingSmall
                                    Label {visible:Weather.knownDirection(modelData.windDirection);text:"↑";rotation:visible?modelData.windDirection:0;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.highlightColor}
                                    Label {text:Weather.direction(modelData.windDirection);font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                                }
                            }
                        }
                    }
                    Connections {
                        target:weather
                        onSelectedChanged:hourlyFlick.contentX=0
                    }
                    HorizontalScrollDecorator {}
                }
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:qsTr("Wind speed and direction from which the wind blows.")}
                SectionHeader { text: qsTr("Next 24 hours · Temperature") }
                ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;hours:weather.hourly.slice(0,24)}
                SectionHeader { text: qsTr("Next 24 hours · Precipitation") }
                ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;mode:"amount";hours:page.amountHours}
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:page.amountSummary.count?Precip.format(page.amountSummary.total)+qsTr(" total across ")+page.amountSummary.count+qsTr(" forecast hours")+(page.amountSummary.count<24?qsTr(" (partial)"):""):qsTr("Precipitation amount unavailable")}
                SectionHeader { text: weather.source==="metoffice"?qsTr("Daily forecast · UTC periods"):qsTr("Daily forecast") }
                Row {
                    x: Theme.horizontalPageMargin
                    width: parent.width - 2*x
                    height: Math.max(minHeading.implicitHeight, maxHeading.implicitHeight, rainHeading.implicitHeight)
                    Item { width: parent.width*0.53; height: 1 }
                    Label { id: minHeading; width: parent.width*0.15; text: qsTr("Min"); horizontalAlignment: Text.AlignHCenter; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                    Label { id: maxHeading; width: parent.width*0.15; text: qsTr("Max"); horizontalAlignment: Text.AlignHCenter; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor }
                    Label { id: rainHeading; width: parent.width*0.17; text: qsTr("Precip. %"); horizontalAlignment: Text.AlignRight; font.pixelSize: Theme.fontSizeExtraSmall; color: Theme.secondaryColor; wrapMode: Text.WordWrap }
                }
                Repeater {
                    model: weather.daily
                    delegate: BackgroundItem {
                        onClicked: pageStack.push(Qt.resolvedUrl("DayPage.qml"),{weather:weather,day:modelData})
                        width: parent.width
                        height: Theme.itemSizeMedium + dailyWind.implicitHeight + Theme.paddingSmall
                        Row {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: Theme.horizontalPageMargin
                            anchors.rightMargin: Theme.horizontalPageMargin
                            height: Theme.itemSizeMedium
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
                        Label {
                            id:dailyWind
                            x:Theme.horizontalPageMargin
                            y:Theme.itemSizeMedium
                            width:parent.width-2*x
                            wrapMode:Text.WordWrap
                            font.pixelSize:Theme.fontSizeExtraSmall
                            color:Theme.secondaryColor
                            text:weather.source==="metoffice"
                                 ? qsTr("Midday wind: %1 · from %2").arg(weather.wind(modelData.wind)).arg(Weather.direction(modelData.windDirection))
                                 : qsTr("Max wind: %1 · dominant %2").arg(weather.wind(modelData.wind)).arg(Weather.direction(modelData.windDirection))
                        }
                    }
                }
                SectionHeader { text: qsTr("Weather details") }
                WindCompass {x:Theme.horizontalPageMargin;width:parent.width-2*x;bearing:weather.current.wind_direction_10m;speed:weather.wind(weather.current.wind_speed_10m)}
                DetailItem { label: qsTr("Wind gusts"); value: weather.wind(weather.current.wind_gusts_10m) }
                DetailItem { label: qsTr("Humidity"); value: Weather.value(weather.current.relative_humidity_2m,"%") }
                DetailItem { label: qsTr("Pressure"); value: Weather.value(weather.current.pressure_msl," hPa") }
                DetailItem { label: qsTr("Visibility"); value: weather.distance(weather.current.visibility) }
                UvIndicator {x:Theme.horizontalPageMargin;width:parent.width-2*x;uv:weather.current.uv}
                DetailItem { label: qsTr("Sunrise"); value: weather.sunTime(weather.daily[0],"sunrise") }
                DetailItem { label: qsTr("Sunset"); value: weather.sunTime(weather.daily[0],"sunset") }
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.source==="metoffice";text:qsTr("Sunrise and sunset are calculated for the selected location (approximate).");wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                Label {
                    x: Theme.horizontalPageMargin; width: parent.width-2*x
                    text: (weather.source==="metoffice"?"Powered by Met Office data":weather.sourceLabel)+qsTr("\nForecast estimate · Retrieved: ")+weather.lastUpdated
                    color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeExtraSmall; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
                }
            }
        }
        VerticalScrollDecorator {}
    }
}
