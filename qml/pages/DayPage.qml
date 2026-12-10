import QtQuick 2.6
import Sailfish.Silica 1.0
import "../components"
import "../components/Weather.js" as Weather
Page {
    id: page
    property var weather
    property var day
    readonly property var hours:weather.hourly.filter(function(h){return h.time.substring(0,10)===day.date})
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            PageHeader {title:Weather.dayName(day.date);description:day.date}
            WeatherIcon {anchors.horizontalCenter:parent.horizontalCenter;width:Theme.itemSizeHuge*1.5;height:width;code:day.code}
            Label {anchors.horizontalCenter:parent.horizontalCenter;text:Weather.description(day.code)}
            DetailItem {label:"High";value:weather.temp(day.high)}
            DetailItem {label:"Low";value:weather.temp(day.low)}
            DetailItem {label:"Rain probability";value:Weather.value(day.rain,"%")}
            DetailItem {label:day.windLabel||"Maximum wind";value:weather.wind(day.wind)}
            DetailItem {label:"Maximum gusts";value:weather.wind(day.gusts)}
            DetailItem {label:"Sunrise";value:weather.sunTime(day,"sunrise")}
            DetailItem {label:"Sunset";value:weather.sunTime(day,"sunset")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.source==="metoffice";text:"Sunrise and sunset are calculated (UTC; approximate).";wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor}
            SectionHeader {text:"Temperature";visible:page.hours.length>0}
            ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;hours:page.hours;visible:page.hours.length>0}
            SectionHeader {text:"Rain probability";visible:page.hours.length>0}
            ForecastGraph {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.itemSizeHuge*1.9;temperatureUnit:weather.temperatureUnit;zone:weather.zone;mode:"rain";hours:page.hours;visible:page.hours.length>0}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;color:Theme.secondaryColor;text:page.hours.length?"Hourly times: "+weather.zone:"No hourly forecast available for this day."}
            Repeater {
                model:page.hours
                delegate:DetailItem {label:Weather.clock(modelData.time)+"  "+Weather.description(modelData.code);value:weather.temp(modelData.temperature)+" · "+Weather.value(modelData.rain,"%")}
            }
        }
        VerticalScrollDecorator {}
    }
}
