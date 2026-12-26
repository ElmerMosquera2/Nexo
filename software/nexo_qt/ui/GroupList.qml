import QtQuick
import QtQuick.Controls.Basic

Card {
    property alias model: view.model
    property alias delegate: view.delegate
    property string emptyText: "Sin registros"
    ListView {
        id: view
        anchors.fill: parent
        anchors.margins: 5
        clip: true
        ScrollBar.vertical: ScrollBar {}
    }
    Caption {
        anchors.centerIn: parent
        muted: true
        visible: !view.count
        text: parent.emptyText
    }
}
