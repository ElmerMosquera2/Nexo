import QtQuick
import QtQuick.Effects

Rectangle {
    radius: 24
    color: Qt.alpha(win.solidColor, 1 - 0.65 * Math.max(0, prefs.transparency) / 100)
    border.color: prefs.transparency === 0 ? "transparent" : prefs.dark ? "#30ffffff" : "#c0ffffff"
    layer.enabled: prefs.transparency > 0 && GraphicsInfo.api !== GraphicsInfo.Software
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowVerticalOffset: 6
        shadowBlur: 0.65
        shadowOpacity: prefs.dark ? 0.45 : 0.12
    }
}
