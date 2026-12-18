import QtQuick
import QtQuick.Controls.Basic

TextField {
    id: control

    property bool borderless: false

    implicitHeight: borderless ? Math.max(44, Theme.fs16 + 22) : Math.max(36, Theme.fs13 + 22)
    leftPadding: borderless ? 16 : 12
    rightPadding: borderless ? 16 : 12
    font.pixelSize: borderless ? Theme.fs16 : Theme.fs13
    font.weight: Font.Normal
    color: Theme.lab
    placeholderTextColor: Theme.lab2
    selectionColor: Theme.accent
    selectedTextColor: Theme.accentText
    selectByMouse: true

    Accessible.role: Accessible.EditableText
    Accessible.name: placeholderText

    background: Item {
        // Anillo de foco visible (2 px en acento, separado 2 px)
        Rectangle {
            visible: !control.borderless && control.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: 13
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
        }

        Rectangle {
            anchors.fill: parent
            visible: !control.borderless
            radius: 10
            color: Theme.fill
            border.width: control.activeFocus ? 1 : 0
            border.color: Theme.accent
            opacity: control.enabled ? 1.0 : 0.45

            Behavior on color {
                enabled: !Theme.reducirMovimiento
                ColorAnimation { duration: Theme.animFast }
            }
        }
    }
}
