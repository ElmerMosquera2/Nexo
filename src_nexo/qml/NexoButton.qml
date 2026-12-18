import QtQuick
import QtQuick.Controls.Basic

Button {
    id: control

    // Variantes (sección 6): "accent" | "neutral" | "glass" | "row" | "rowAccent" | "circle" | "error"
    property string variant: "neutral"

    readonly property bool esCirculo: variant === "circle"

    implicitHeight: esCirculo ? Math.max(32, Theme.fs16 + 16) : Math.max(34, contentItem.implicitHeight + 14)
    implicitWidth: esCirculo ? implicitHeight : Math.max(implicitHeight, contentItem.implicitWidth + leftPadding + rightPadding)
    leftPadding: esCirculo ? 0 : (variant === "row" || variant === "rowAccent" ? 12 : 16)
    rightPadding: esCirculo ? 0 : (variant === "row" || variant === "rowAccent" ? 12 : 16)
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus

    // Estado presionado: escala 0.94 y brillo 90 % (sección 6 y 7)
    scale: (control.down && control.enabled) ? 0.94 : 1.0
    opacity: !control.enabled ? 0.40 : (control.down ? 0.90 : 1.0)

    Behavior on scale {
        enabled: !Theme.reducirMovimiento
        NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
        enabled: !Theme.reducirMovimiento
        NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
    }

    property string accessibleName: ""

    Accessible.role: Accessible.Button
    Accessible.name: control.accessibleName.length > 0 ? control.accessibleName : control.text

    contentItem: Text {
        text: control.text
        font.pixelSize: control.esCirculo ? Theme.fs16 : (control.variant === "row" || control.variant === "rowAccent" ? Theme.fs12 : Theme.fs13)
        font.weight: Font.Medium
        font.features: ({ "tnum": 1 })
        color: {
            if (control.variant === "accent") return Theme.accentText
            if (control.variant === "rowAccent") return Theme.accent
            if (control.variant === "error") return Theme.errorText
            return Theme.lab
        }
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Item {
        // Anillo de foco visible de 2 px en acento, separado 2 px (sección 8)
        Rectangle {
            visible: control.visualFocus || control.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: Math.min(Theme.radiusPill, (height) / 2)
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
        }

        Rectangle {
            id: pillBg
            anchors.fill: parent
            radius: Math.min(Theme.radiusPill, Math.min(width, height) / 2)
            color: {
                if (control.variant === "accent") {
                    return control.hovered && control.enabled ? Qt.darker(Theme.accent, 1.06) : Theme.accent
                }
                if (control.variant === "rowAccent") {
                    return control.hovered && control.enabled ? Qt.alpha(Theme.accent, 0.24) : Theme.selectionBg
                }
                if (control.variant === "error") {
                    return control.hovered && control.enabled ? Theme.errorBadgeBg : Theme.errorBg
                }
                if (control.variant === "glass") {
                    if (Theme.reducirTransparencia) return Theme.solid
                    return control.hovered && control.enabled ? Theme.fill : Theme.glassTint
                }
                // "neutral", "row", "circle"
                return control.hovered && control.enabled ? Qt.alpha(Theme.lab, Theme.lightMode ? 0.12 : 0.20) : Theme.fill
            }
            border.width: control.variant === "glass" ? 1 / Math.max(1, Screen.devicePixelRatio) : 0
            border.color: control.variant === "glass" ? Theme.sep : "transparent"

            Behavior on color {
                enabled: !Theme.reducirMovimiento
                ColorAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }
        }
    }
}
