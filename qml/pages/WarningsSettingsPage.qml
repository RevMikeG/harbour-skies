import QtQuick 2.6
import Sailfish.Silica 1.0
Dialog {
    id:dialog
    property var warnings
    canAccept:!enable.checked||key.text.trim().length>0
    onAccepted:warnings.configure(key.text,enable.checked)
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            DialogHeader {title:"UK weather warnings";acceptText:"Save"}
            TextSwitch {id:enable;text:"Enable official warnings";checked:warnings.enabled;description:"Check every minute while Skies is in the foreground."}
            TextField {id:key;width:parent.width;label:"NSWWS API key";placeholderText:"Paste warnings subscription key";text:warnings.apiKey;echoMode:TextInput.Password;inputMethodHints:Qt.ImhSensitiveData|Qt.ImhNoPredictiveText|Qt.ImhNoAutoUppercase}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeSmall;text:"Requires the free National Severe Weather Warnings subscription in Met Office Weather DataHub. It is separate from Global Spot. Your key is stored locally in private, unencrypted app storage. All UK warning boundaries are downloaded; your saved coordinates are compared on-device."}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"Met Office DataHub";onClicked:Qt.openUrlExternally("https://datahub.metoffice.gov.uk/pricing/warnings")}
        }
        VerticalScrollDecorator {}
    }
}
