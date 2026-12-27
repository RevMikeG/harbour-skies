.pragma library
// Automatic attempts are bounded, with at most one system-interaction read per slot.
// A foreground transition may
// resume the schedule but never resets the consecutive failure counter.
function delay(failures) {
    if (failures === 0) return 1000
    if (failures < 1 || failures > 5) return 0
    return [5000,15000,60000,120000,300000][failures-1]
}
function canRead(stored,busy,editing,active,failures,manual) {
    return stored && !busy && !editing && active && (manual || failures<=5)
}

// First try silently once the app is active; allow the same mode as the manual
// unlock button after a failed read, but never repeat it automatically.
function automaticUnlock(failures, interactiveUsed) {
    return failures === 1 && !interactiveUsed
}
