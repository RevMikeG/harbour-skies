import QtQuick 2.6
import Sailfish.Silica 1.0
Dialog {
    id: dialog
    property var weather
    canAccept: provider.currentIndex!==1 || keyField.text.trim().length>0
    onAccepted: weather.configure(provider.currentIndex===1?"metoffice":"openmeteo",keyField.text,temp.currentIndex===1?"F":"C",["mph","km/h","m/s"][wind.currentIndex],distance.currentIndex===1?"km":"mi",automatic.checked)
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
                text: provider.currentIndex===1?"The key is saved in private app storage (not encrypted) and sent only to Met Office DataHub via HTTPS. Save to test the connection.":"No API key is required for non-commercial use."
            }
            ComboBox { id: temp; label:"Temperature"; currentIndex:weather.temperatureUnit==="F"?1:0; menu:ContextMenu {MenuItem{text:"Celsius"} MenuItem{text:"Fahrenheit"}} }
            ComboBox { id: wind; label:"Wind speed"; currentIndex:Math.max(0,["mph","km/h","m/s"].indexOf(weather.windUnit)); menu:ContextMenu {MenuItem{text:"mph"} MenuItem{text:"km/h"} MenuItem{text:"m/s"}} }
            ComboBox { id: distance; label:"Distance"; currentIndex:weather.distanceUnit==="km"?1:0; menu:ContextMenu {MenuItem{text:"Miles"} MenuItem{text:"Kilometres"}} }
            TextSwitch { id: automatic; text:"Automatic refresh"; description:"Every hour while Skies is running"; checked:weather.autoRefresh }
        }
        VerticalScrollDecorator {}
    }
}
