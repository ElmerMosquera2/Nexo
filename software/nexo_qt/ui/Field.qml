import QtQuick
import QtQuick.Controls.Basic

TextField {
    implicitHeight: font.pixelSize + 22
    font.pixelSize: win.controlSize + 1
    leftPadding: 12
    color: win.ink
    placeholderTextColor: win.secondary
    Accessible.name: placeholderText
    selectByMouse: true
    maximumLength: 100
    background: Rectangle {
        radius: 10
        color: win.fill
        border.width: parent.activeFocus ? 2 : 0
        border.color: win.accent
    }
}
