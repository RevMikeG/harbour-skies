import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../components/Weather.js" as Weather
import "../components/Precipitation.js" as Precip
Page {
    id: page
    property var weather
    property var day
    readonly property var hours:weather.hourly.filter(function(h){return h.time.substring(0,10)===day.date})
    readonly property var amountHours:Precip.dayHours(weather.hourly,day.date)
    readonly property var amountSummary:Precip.summary(amountHours)
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            PageHeader {title:Weather.dayName(day.date);description:day.date+(weather.source==="metoffice"?qsTr(" · UTC period"):"")}
            WeatherIcon {anchors.horizontalCenter:parent.horizontalCenter;width:Theme.itemSizeHuge*1.5;height:width;code:day.code}
            Label {anchors.horizontalCenter:parent.horizontalCenter;text:Weather.description(day.code)}
            DetailItem {label: qsTr("High");value:weather.temp(day.high)}
            DetailItem {label: qsTr("Low");value:weather.temp(day.low)}
            DetailItem {label: qsTr("Rain probability");value:Weather.value(day.rain,"%")}
            DetailItem {label:Precip.amount(day.precipitation)!==null?qsTr("Daily precipitation"):qsTr("Available forecast precipitation");value:Precip.amount(day.precipitation)!==null?Precip.format(day.precipitation):page.amountSummary.count?Precip.format(page.amountSummary.total)+" ("+page.amountSummary.count+" h)":"—"}
            DetailItem {label:weather.source==="metoffice"?qsTr("Midday wind"):qsTr("Maximum wind");value:weather.wind(day.wind)}
            DetailItem {label:weather.source==="metoffice"?qsTr("Midday wind direction"):qsTr("Dominant wind direction");value:Weather.direction(day.windDirection)}
            DetailItem {label:weather.source==="metoffice"?qsTr("Midday gusts"):qsTr("Maximum gusts");value:weather.wind(day.gusts)}
            DetailItem {label: qsTr("Sunrise");value:weather.sunTime(day,"sunrise")}
            DetailItem {label: qsTr("Sunset");value:weather.sunTime(day,"sunset")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.source==="metoffice";text:qsTr("Sunrise and sunset are calculated (approximate).");wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
            SectionHeader {text: qsTr("Temperature");visible:page.hours.length>0}
            ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;hours:page.hours;visible:page.hours.length>0}
            SectionHeader {text: qsTr("Precipitation amount");visible:page.amountHours.length>0}
            ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;mode:"amount";hours:page.amountHours;visible:page.amountHours.length>0}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeExtraSmall;visible:page.amountHours.length>0;text:qsTr("Amounts include rain and melted snow, measured over the hour ending at the indicated time.")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;color:Theme.secondaryColor;text:page.hours.length?qsTr("Hourly times: ")+weather.zone:qsTr("No hourly forecast available for this day.")}
            Repeater {
                model:page.hours
                delegate:Column {
                    width:parent.width
                    DetailItem {label:Weather.clock(modelData.displayTime||modelData.time)+"  "+Weather.description(modelData.code);value:weather.temp(modelData.temperature)+" · "+Weather.value(modelData.rain,"%")+" · "+Precip.format(modelData.precipitation)}
                    DetailItem {label:qsTr("Wind from %1").arg(Weather.direction(modelData.windDirection));value:weather.wind(modelData.wind)}
                    DetailItem {label:qsTr("Wind gusts");value:weather.wind(modelData.gusts)}
                }
            }
        }
        VerticalScrollDecorator {}
    }
}
