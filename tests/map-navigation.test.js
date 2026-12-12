const fs=require("fs"),assert=require("assert");
const map=fs.readFileSync("qml/pages/RadarPage.qml","utf8");
assert(/\bbackNavigation:\s*false\b/.test(map));
assert(map.includes('text: qsTr("Back");onClicked:{page.playing=false;pageStack.pop()}'));
assert(map.includes('text: qsTr("Centre")'));
assert(map.includes('text: qsTr("Layers")'));
assert(!/\bbackNavigation:\s*false\b/.test(fs.readFileSync("qml/pages/ForecastPage.qml","utf8")));
console.log("Map navigation source checks passed");
