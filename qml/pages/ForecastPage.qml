import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../components/Weather.js" as Weather
import "../components/Precipitation.js" as Precip
import "../components/ForecastUI.js" as UI
Page {
    id: page
    property var weather
    property var warnings
    allowedOrientations: Orientation.All
    readonly property var amountHours:weather.hourly.slice(0,24)
    readonly property var amountSummary:Precip.summary(amountHours)
    readonly property var weekRange:UI.weekRange(weather.daily)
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
                height:visible?Math.max(Theme.itemSizeSmall,locationDots.height+2*Theme.paddingSmall):0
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
                text:weather.locations.length>1?qsTr("Swipe to change location · %1 of %2").arg(weather.selected+1).arg(weather.locations.length):qsTr("Tap location heading to manage places")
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
            Button {anchors.horizontalCenter:parent.horizontalCenter;visible:!weather.available;text: qsTr("Weather map");onClicked:pageStack.push(Qt.resolvedUrl("RadarPage.qml"),{weather:page.weather,warnings:page.warnings})}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.cached;wrapMode:Text.WordWrap;color:Theme.highlightColor;text:qsTr("Cached forecast — retrieved ")+weather.lastUpdated}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.keyBusy||weather.keyError!=="";text:weather.keyBusy?qsTr("Accessing forecast key…"):weather.keyError;wrapMode:Text.WordWrap;color:Theme.highlightColor}
            BusyIndicator { anchors.horizontalCenter: parent.horizontalCenter; size: BusyIndicatorSize.Large; running: weather.loading; visible: running }
            Label { x: Theme.horizontalPageMargin; width: parent.width-2*x; visible: weather.errorMessage!==""; text: weather.errorMessage; wrapMode: Text.WordWrap; color: Theme.secondaryColor }
            ViewPlaceholder {
                width:parent.width
                height:enabled?Theme.itemSizeHuge*2:0
                enabled:!weather.available&&!weather.loading&&weather.errorMessage===""&&!weather.keyBusy
                text:qsTr("No forecast data")
            }
            Column {
                width: parent.width
                visible: weather.available
                spacing: Theme.paddingMedium
                Item {
                    id:conditions
                    x:Theme.horizontalPageMargin
                    width:parent.width-2*x
                    height:conditionsRow.height
                    Column {
                        id:conditionsRow
                        width:parent.width
                        spacing:Theme.paddingSmall
                        Row {
                            width:parent.width
                            spacing:Theme.paddingMedium
                            Column {
                                width:parent.width-weatherSymbol.width-parent.spacing
                                anchors.verticalCenter:parent.verticalCenter
                                Label {
                                    width:parent.width
                                    text:weather.temp(weather.current.temperature_2m)
                                    font.pixelSize:Theme.fontSizeHuge*1.8
                                    truncationMode:TruncationMode.Fade
                                }
                                Label {
                                    width:parent.width
                                    text:Weather.description(weather.current.weather_code)
                                    wrapMode:Text.WordWrap
                                    font.pixelSize:Theme.fontSizeLarge
                                }
                            }
                            WeatherIcon {
                                id:weatherSymbol
                                width:Math.min(parent.width*0.36,Theme.itemSizeHuge*1.5)
                                height:width
                                anchors.verticalCenter:parent.verticalCenter
                                code:weather.current.weather_code;night:weather.current.is_day===0
                            }
                        }
                        Label {
                            width:parent.width
                            text:qsTr("Feels like ")+weather.temp(weather.current.apparent_temperature)
                            color:Theme.secondaryColor;wrapMode:Text.WordWrap
                        }
                        Label {
                            width:parent.width
                            visible:weather.daily.length>0
                            text:weather.daily.length?qsTr("High %1 · Low %2").arg(weather.temp(weather.daily[0].high)).arg(weather.temp(weather.daily[0].low)):""
                            color:Theme.secondaryColor;wrapMode:Text.WordWrap
                        }
                    }
                    LocationSwipeArea {
                        anchors.fill:parent
                        selectedIndex:weather.selected;locationCount:weather.locations.length
                        onLocationRequested:page.selectLocation(index)
                    }
                }
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:qsTr("Forecast estimate for ")+Weather.clock(weather.current.displayTime||weather.current.time)+" "+weather.zone}
                Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("Weather map");onClicked:pageStack.push(Qt.resolvedUrl("RadarPage.qml"),{weather:page.weather,warnings:page.warnings})}
                SectionHeader { text: qsTr("Hourly forecast · ")+weather.zone }
                Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:qsTr("Temperature · precipitation chance and amount · wind")}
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
                                width: Theme.itemSizeLarge+Theme.paddingMedium
                                spacing: Theme.paddingSmall
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.clock(modelData.displayTime||modelData.time); font.pixelSize: Theme.fontSizeExtraSmall }
                                WeatherIcon { anchors.horizontalCenter: parent.horizontalCenter; width: Theme.itemSizeSmall; height: width; code: modelData.code; night: modelData.night }
                                Label { width:parent.width;horizontalAlignment:Text.AlignHCenter;text:weather.temp(modelData.temperature);font.pixelSize:Theme.fontSizeMedium }
                                Rectangle {width:parent.width-2*Theme.paddingSmall;height:1;anchors.horizontalCenter:parent.horizontalCenter;color:Theme.secondaryColor;opacity:0.22}
                                Label { anchors.horizontalCenter: parent.horizontalCenter; text: Weather.value(modelData.rain,"%"); color: Theme.highlightColor; font.pixelSize: Theme.fontSizeExtraSmall }
                                Label {anchors.horizontalCenter:parent.horizontalCenter;text:Precip.format(modelData.precipitation);font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
                                Rectangle {width:parent.width-2*Theme.paddingSmall;height:1;anchors.horizontalCenter:parent.horizontalCenter;color:Theme.secondaryColor;opacity:0.22}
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
                Label {
                    x:Theme.horizontalPageMargin;width:parent.width-2*x
                    text:qsTr("Daily low–high · shared weekly temperature scale · precipitation chance")
                    wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor
                }
                Repeater {
                    model:weather.daily
                    delegate:BackgroundItem {
                        id:dailyItem
                        width:parent.width
                        height:dailyContent.height+2*Theme.paddingSmall
                        onClicked:pageStack.push(Qt.resolvedUrl("DayPage.qml"),{weather:weather,day:modelData})
                        Column {
                            id:dailyContent
                            x:Theme.horizontalPageMargin;y:Theme.paddingSmall;width:parent.width-2*x
                            spacing:Theme.paddingSmall
                            Row {
                                width:parent.width;height:Math.max(Theme.itemSizeSmall,dayLabel.implicitHeight)
                                Label {id:dayLabel;width:parent.width*0.48;anchors.verticalCenter:parent.verticalCenter;text:Weather.dayName(modelData.date);font.pixelSize:Theme.fontSizeSmall;wrapMode:Text.WordWrap}
                                Item {
                                    width:parent.width*0.22;height:parent.height
                                    WeatherIcon {anchors.centerIn:parent;width:Math.min(parent.width,parent.height);height:width;code:modelData.code}
                                }
                                Label {width:parent.width*0.30;anchors.verticalCenter:parent.verticalCenter;horizontalAlignment:Text.AlignRight;text:Weather.value(modelData.rain,"%");color:Theme.highlightColor;font.pixelSize:Theme.fontSizeSmall}
                            }
                            Row {
                                width:parent.width;height:Math.max(lowLabel.implicitHeight,highLabel.implicitHeight,Theme.paddingMedium)
                                Label {id:lowLabel;width:parent.width*0.20;anchors.verticalCenter:parent.verticalCenter;text:weather.temp(modelData.low);color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeSmall}
                                TemperatureRangeBar {
                                    width:parent.width*0.60;height:Theme.paddingMedium
                                    anchors.verticalCenter:parent.verticalCenter
                                    range:UI.dayRange(modelData,page.weekRange)
                                }
                                Label {id:highLabel;width:parent.width*0.20;anchors.verticalCenter:parent.verticalCenter;text:weather.temp(modelData.high);horizontalAlignment:Text.AlignRight;font.pixelSize:Theme.fontSizeSmall}
                            }
                            Label {
                                width:parent.width;wrapMode:Text.WordWrap
                                font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor
                                text:weather.source==="metoffice"
                                    ? qsTr("Midday wind: %1 · from %2").arg(weather.wind(modelData.wind)).arg(Weather.direction(modelData.windDirection))
                                    : qsTr("Max wind: %1 · dominant %2").arg(weather.wind(modelData.wind)).arg(Weather.direction(modelData.windDirection))
                            }
                            Rectangle {width:parent.width;height:1;color:Theme.secondaryColor;opacity:0.20}
                        }
                    }
                }
                SectionHeader { text: qsTr("Weather details") }
                WindCompass {x:Theme.horizontalPageMargin;width:parent.width-2*x;bearing:weather.current.wind_direction_10m;speed:weather.wind(weather.current.wind_speed_10m)}
                Grid {
                    id:weatherMetrics
                    x:Theme.horizontalPageMargin;width:parent.width-2*x
                    columns:width>=Theme.itemSizeHuge*3?3:2
                    spacing:Theme.paddingMedium
                    readonly property real metricWidth:(width-(columns-1)*spacing)/columns
                    WeatherMetric {width:weatherMetrics.metricWidth;heading:qsTr("Wind gusts");reading:weather.wind(weather.current.wind_gusts_10m)}
                    WeatherMetric {width:weatherMetrics.metricWidth;heading:qsTr("Humidity");reading:Weather.value(weather.current.relative_humidity_2m,"%")}
                    WeatherMetric {width:weatherMetrics.metricWidth;heading:qsTr("Pressure");reading:Weather.value(weather.current.pressure_msl," hPa")}
                    WeatherMetric {width:weatherMetrics.metricWidth;heading:qsTr("Visibility");reading:weather.distance(weather.current.visibility)}
                    WeatherMetric {width:weatherMetrics.metricWidth;heading:qsTr("Sunrise");reading:weather.sunTime(weather.daily[0],"sunrise")}
                    WeatherMetric {width:weatherMetrics.metricWidth;heading:qsTr("Sunset");reading:weather.sunTime(weather.daily[0],"sunset")}
                }
                UvIndicator {x:Theme.horizontalPageMargin;width:parent.width-2*x;uv:weather.current.uv}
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
