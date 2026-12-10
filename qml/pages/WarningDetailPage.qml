import QtQuick 2.6
import Sailfish.Silica 1.0
Page {
    id:page
    property var warnings
    property var warning
    function lines(value){if(Array.isArray(value))return value.join("\n\n");return typeof value==="string"?value:""}
    SilicaFlickable {
        anchors.fill:parent;contentHeight:content.height+Theme.paddingLarge
        Column {
            id:content;width:parent.width;spacing:Theme.paddingMedium
            PageHeader {title:warning.level+qsTr(" warning");description:warning.types}
            Rectangle {x:Theme.horizontalPageMargin;width:parent.width-2*x;height:Theme.paddingSmall;color:warnings.colour(warning.level)}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;text:warning.headline;wrapMode:Text.WordWrap;textFormat:Text.PlainText;font.pixelSize:Theme.fontSizeLarge}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;text:qsTr("Valid from: ")+warnings.dateTime(warning.from)+qsTr("\nValid until: ")+warnings.dateTime(warning.to);font.pixelSize:Theme.fontSizeSmall;color:Theme.secondaryColor}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;visible:!warnings.fresh||warning.to<=warnings.now;text:qsTr("This warning may have changed or expired. Check the official website.");color:Theme.highlightColor}
            SectionHeader {text: qsTr("Further details");visible:warning.details!==""}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;text:warning.details;visible:text!=="";wrapMode:Text.WordWrap;textFormat:Text.PlainText}
            SectionHeader {text: qsTr("What to expect");visible:page.lines(warning.expect)!==""}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;text:page.lines(warning.expect);visible:text!=="";wrapMode:Text.WordWrap;textFormat:Text.PlainText}
            SectionHeader {text: qsTr("What should I do?");visible:page.lines(warning.action)!==""}
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;text:page.lines(warning.action);visible:text!=="";wrapMode:Text.WordWrap;textFormat:Text.PlainText}
            SectionHeader {text: qsTr("Affected areas");visible:warning.areas.length>0}
            Repeater {
                model:warning.areas
                delegate:Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;textFormat:Text.PlainText;text:(modelData.regionName||"")+(Array.isArray(modelData.subRegions)?": "+modelData.subRegions.join(", "):"");font.pixelSize:Theme.fontSizeSmall}
            }
            Label {x:Theme.horizontalPageMargin;width:parent.width-2*x;wrapMode:Text.WordWrap;color:Theme.secondaryColor;font.pixelSize:Theme.fontSizeExtraSmall;text:"Powered by Met Office data · National Severe Weather Warnings Service · Crown copyright"}
            Button {anchors.horizontalCenter:parent.horizontalCenter;text: qsTr("Official warning website");onClicked:Qt.openUrlExternally("https://weather.metoffice.gov.uk/warnings-and-advice/uk-warnings")}
        }
        VerticalScrollDecorator {}
    }
}
