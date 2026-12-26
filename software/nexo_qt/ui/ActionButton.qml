import QtQuick
import QtQuick.Controls.Basic

Button {
    id: control
    property int textSize: win.controlSize
    property bool multiline: false
    property bool primary: false
    property bool selected: false
    property bool danger: false
    verticalPadding: 3
    implicitHeight: Math.max(34, label.implicitHeight + 10)
    implicitWidth: Math.max(32, label.implicitWidth + (text.length === 1 ? 12 : 24))
    opacity: enabled ? 1 : 0.4
    scale: down && !prefs.reduceMotion ? 0.94 : 1
    Behavior on scale {
        enabled: !prefs.reduceMotion
        NumberAnimation {
            duration: 150
        }
    }
    Keys.onReturnPressed: click()
    contentItem: Caption {
        id: label
        wrapMode: control.multiline ? Text.Wrap : Text.NoWrap
        elide: control.multiline ? Text.ElideNone : Text.ElideRight
        text: control.text
        font.pixelSize: control.textSize
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: control.primary ? "white" : control.danger ? win.red : win.ink
    }
    background: Rectangle {
        radius: height / 2
        color: control.primary ? win.actionColor : control.selected ? win.selection : win.fill
        border.width: control.visualFocus ? 2 : 0
        border.color: control.primary ? win.ink : win.accent
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: control.down ? "#22000000" : control.hovered ? "#11787880" : "transparent"
        }
    }
}
