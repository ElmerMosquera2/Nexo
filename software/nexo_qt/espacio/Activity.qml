import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: section
    property bool notifications: false
    property bool extensions: false
    // Los eventos de inventario conservan el ID interno para trazabilidad.
    function publicDetail(detail) {
        return detail.replace(/^#\d+ · /, "")
    }
    spacing: 16
    Toolbar {
        Layout.fillWidth: true
        action: notifications ? "Marcar como leídas" : ""
        available: win.unread > 0
        onTriggered: pos.submit(action, {})
    }
    GroupList {
        Layout.fillWidth: true
        Layout.fillHeight: true
        model: section.extensions ? [] : pos.events
        emptyText: section.extensions ? "No hay extensiones integradas" : "Sin actividad"
        delegate: Entry {
            text: modelData.action + " · " + section.publicDetail(modelData.detail)
            detail: modelData.time
            status: section.notifications && !modelData.seen ? "Nueva" : ""
            onClicked: {
                record.item = modelData;
                record.open();
            }
        }
    }
    Panel {
        id: record
        property var item: ({})
        ColumnLayout {
            width: parent.width
            spacing: 12
            Caption {
                text: record.item.action || ""
                font.pixelSize: 20
            }
            Caption {
                text: record.item.time || ""
                muted: true
            }
            Caption {
                text: section.publicDetail(record.item.detail || "")
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                elide: Text.ElideNone
            }
            ActionButton {
                Layout.alignment: Qt.AlignRight
                text: "Cerrar"
                onClicked: record.close()
            }
        }
    }
}
