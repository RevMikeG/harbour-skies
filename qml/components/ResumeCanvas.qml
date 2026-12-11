import QtQuick 2.6

// A hidden Sailfish window can release its scene graph while QML data stays
// unchanged. Repaint on restoration, not just when forecast values change.
Canvas {
    id: surface
    renderTarget: Canvas.Image
    renderStrategy: Canvas.Immediate

    function restoreDrawing() {
        if (available && visible) requestPaint()
        // Coalesce lifecycle notifications and paint once more after the
        // window/cover transition has had time to restore its graphics surface.
        if (visible) restoreTimer.restart()
    }

    onAvailableChanged: if (available) restoreDrawing()
    onVisibleChanged: if (visible) restoreDrawing()
    Component.onCompleted: restoreDrawing()

    Connections {
        target: Qt.application
        onStateChanged: surface.restoreDrawing()
    }

    Timer {
        id: restoreTimer
        interval: 350
        repeat: false
        onTriggered: if (surface.available && surface.visible) surface.requestPaint()
    }
}
