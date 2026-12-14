.pragma library
// Automatic attempts must be silent and bounded. A foreground transition may
// resume the schedule but never resets the consecutive failure counter.
function delay(failures) {
    if (failures < 1 || failures > 5) return 0
    return [5000,15000,60000,120000,300000][failures-1]
}
function canRead(stored,busy,editing,active,failures,manual) {
    return stored && !busy && !editing && active && (manual || failures<=5)
}
