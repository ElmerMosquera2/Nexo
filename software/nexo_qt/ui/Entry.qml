import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

ItemDelegate {
    id: entry
    property string detail
    property string status
    property bool warning
    property string rowAction
    width: ListView.view.width
    height: Math.max(62, implicitContentHeight + 18)
    Accessible.name: text + " " + detail + " " + rowAction
    Keys.onReturnPressed: click()
    background: Rectangle {
        radius: 9
        color: entry.highlighted ? win.selection : entry.hovered && entry.enabled ? win.fill : "transparent"
        border.width: entry.visualFocus ? 2 : 0
        border.color: win.accent
        Rectangle {
            anchors.bottom: parent.bottom
            x: 10
            width: parent.width - 10
            height: 0.5
            color: win.fill
        }
    }
    contentItem: RowLayout {
        spacing: 6
        ColumnLayout {
            Layout.leftMargin: 6
            spacing: 2
            Caption {
                Layout.fillWidth: true
                text: entry.text
                objectName: "entryTitle"
                wrapMode: Text.Wrap
                maximumLineCount: 3
            }
            Caption {
                Layout.fillWidth: true
                muted: true
                text: entry.detail
                objectName: "entryDetail"
            }
        }
        Rectangle {
            visible: entry.status !== ""
            radius: 12
            implicitWidth: chip.implicitWidth + 16
            implicitHeight: chip.implicitHeight + 6
            color: entry.warning ? "#33ff9f0a" : win.fill
            Caption {
                id: chip
                anchors.centerIn: parent
                text: entry.status
                font.pixelSize: win.badgeSize
                color: entry.warning ? (prefs.dark ? "#ffb340" : "#985100") : win.secondary
            }
        }
        Rectangle {
            visible: entry.rowAction !== ""
            implicitWidth: Math.max(32, glyph.implicitWidth + 18)
            implicitHeight: Math.max(32, glyph.implicitHeight + 8)
            radius: 16
            color: win.fill
            Caption {
                id: glyph
                text: entry.rowAction
                anchors.centerIn: parent
                font.pixelSize: entry.rowAction === "+" ? win.iconSize : win.controlSize
            }
        }
    }
}
