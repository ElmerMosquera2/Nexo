import QtQuick
import QtQuick.Controls.Basic

Label {
    property bool muted: false
    color: muted ? win.secondary : win.ink
    font.pixelSize: muted ? win.detailSize : win.navigationSize
    font.weight: muted ? Font.Normal : Font.Medium
    textFormat: Text.PlainText
    elide: Text.ElideRight
}
