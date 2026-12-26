import QtQuick
import QtQuick.Controls.Basic

Popup {
    anchors.centerIn: Overlay.overlay
    width: 420
    padding: 20
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    background: Card {
        radius: 20
    }
    Overlay.modal: Rectangle {
        color: "#55000000"
    }
}
