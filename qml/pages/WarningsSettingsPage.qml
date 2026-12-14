import QtQuick 2.6
import Sailfish.Silica 1.0
Dialog {
    id:dialog
    property var warnings
    Component.onCompleted:warnings.beginKeyEdit()
    Component.onDestruction:warnings.endKeyEdit()
    canAccept:!warnings.keyBusy&&(!enable.checked||key.text.trim().length>0)
    onAccepted:{warnings.configureAlerts(notify.checked,scope.currentIndex===0,["YELLOW","AMBER","RED"][severity.currentIndex]);warnings.configure(key.text,enable.checked,banner.checked)}
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            DialogHeader {title: qsTr("UK weather warnings");acceptText: qsTr("Save")}
            TextSwitch {id:enable;text: qsTr("Enable official warnings");checked:warnings.enabled;description: qsTr("Check every minute in the foreground.")}
            TextSwitch {id:banner;text:qsTr("Show warnings banner");description:qsTr("Display UK weather warnings on the main forecast page. Notifications are unchanged.");checked:warnings.bannerPreference===null?enable.checked:warnings.showBanner}
            TextField {id:key;width:parent.width;label: qsTr("NSWWS API key");placeholderText: qsTr("Paste warnings subscription key");text:warnings.apiKey;EnterKey.onClicked:focus=false;echoMode:TextInput.Password;inputMethodHints:Qt.ImhSensitiveData|Qt.ImhNoPredictiveText|Qt.ImhNoAutoUppercase}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeSmall;text:qsTr("Requires the free National Severe Weather Warnings subscription in Met Office Weather DataHub. It is separate from Global Spot. Your key is stored using Sailfish Secrets. All UK warning boundaries are downloaded; your saved coordinates are compared on-device.")}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;visible:warnings.keyBusy||warnings.keyError!=="";text:warnings.keyBusy?qsTr("Accessing Sailfish Secrets…"):warnings.keyError;wrapMode:Text.WordWrap;color:Theme.highlightColor}
            Button {
                anchors.horizontalCenter:parent.horizontalCenter
                visible:warnings.keyRecoveryPending
                enabled:!warnings.keyBusy
                text:qsTr("Retry unlock")
                onClicked:{warnings.keyEditing=false;warnings.recoverKey(true);warnings.keyEditing=true}
            }
            SectionHeader {text: qsTr("Notifications")}
            TextSwitch {id:notify;text: qsTr("Weather warning notifications");checked:warnings.notificationsEnabled;description:qsTr("Alert for new or updated official warnings while Skies is running.")}
            ComboBox {id:scope;label: qsTr("Locations");currentIndex:warnings.allLocations?0:1;enabled:notify.checked;menu:ContextMenu {MenuItem{text: qsTr("All saved locations")} MenuItem{text: qsTr("Selected location only")}}}
            ComboBox {id:severity;label: qsTr("Minimum severity");currentIndex:Math.max(0,["YELLOW","AMBER","RED"].indexOf(warnings.minimumLevel));enabled:notify.checked;menu:ContextMenu {MenuItem{text: qsTr("Yellow, amber and red")} MenuItem{text: qsTr("Amber and red")} MenuItem{text: qsTr("Red only")}}}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("Test notification");onClicked:warnings.testNotification()}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor;text:qsTr("With notifications enabled, Skies attempts a check every five minutes when minimised. Sailfish may suspend the process. Alerts do not work when Skies is closed; use official warning channels for safety-critical alerts.")}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text:"Met Office DataHub";onClicked:Qt.openUrlExternally("https://datahub.metoffice.gov.uk/pricing/warnings")}
        }
        VerticalScrollDecorator {}
    }
}
