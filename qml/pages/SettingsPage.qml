import QtQuick 2.6
import Sailfish.Silica 1.0
Dialog {
    id: dialog
    property var weather
    canAccept: !weather.keyBusy && (provider.currentIndex!==1 || keyField.text.trim().length>0) && skiesPlatform.validZone(zoneField.text.trim())
    onAccepted: weather.configure(provider.currentIndex===1?"metoffice":"openmeteo",keyField.text,temp.currentIndex===1?"F":"C",["mph","km/h","m/s"][wind.currentIndex],distance.currentIndex===1?"km":"mi",automatic.checked,zoneField.text.trim())
    SilicaFlickable {
        anchors.fill: parent
        contentHeight: content.height+Theme.paddingLarge
        Column {
            id: content
            width: parent.width
            DialogHeader { title: "Weather settings"; acceptText: "Save and refresh" }
            ComboBox {
                id: provider
                label: "Weather provider"
                currentIndex: weather.source==="metoffice"?1:0
                menu: ContextMenu { MenuItem {text:"Open-Meteo"} MenuItem {text:"Met Office DataHub"} }
            }
            TextField {
                id: keyField
                width: parent.width
                visible: provider.currentIndex===1
                text: weather.apiKey
                label: "Global Spot API key"
                placeholderText: "Paste your API key"
                echoMode: TextInput.Password
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            }
            Label {
                x: Theme.horizontalPageMargin; width:parent.width-2*x
                wrapMode: Text.WordWrap; font.pixelSize:Theme.fontSizeSmall; color:Theme.secondaryColor
                text: provider.currentIndex===1?"The key is saved using Sailfish Secrets and sent only to Met Office DataHub via HTTPS.":"No API key is required for non-commercial use."
            }
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:weather.keyBusy||weather.keyError!=="";text:weather.keyBusy?"Accessing Sailfish Secrets…":weather.keyError;wrapMode:Text.WordWrap;color:Theme.highlightColor}
            TextField {id:zoneField;width:parent.width;label:"Met Office time zone for "+weather.locationName;placeholderText:"Europe/London";text:weather.locationZone;inputMethodHints:Qt.ImhNoAutoUppercase|Qt.ImhNoPredictiveText;errorHighlight:!skiesPlatform.validZone(text.trim())}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeExtraSmall;color:Theme.secondaryColor;text:"Use an IANA time zone, e.g. Europe/London, Europe/Berlin or UTC. Hourly and solar times follow its daylight saving rules; Met Office daily periods remain in UTC."}
            ComboBox { id: temp; label:"Temperature"; currentIndex:weather.temperatureUnit==="F"?1:0; menu:ContextMenu {MenuItem{text:"Celsius"} MenuItem{text:"Fahrenheit"}} }
            ComboBox { id: wind; label:"Wind speed"; currentIndex:Math.max(0,["mph","km/h","m/s"].indexOf(weather.windUnit)); menu:ContextMenu {MenuItem{text:"mph"} MenuItem{text:"km/h"} MenuItem{text:"m/s"}} }
            ComboBox { id: distance; label:"Distance"; currentIndex:weather.distanceUnit==="km"?1:0; menu:ContextMenu {MenuItem{text:"Miles"} MenuItem{text:"Kilometres"}} }
            TextSwitch { id: automatic; text:"Automatic refresh"; description:"Every hour while Skies is running"; checked:weather.autoRefresh }
        }
        VerticalScrollDecorator {}
    }
}
