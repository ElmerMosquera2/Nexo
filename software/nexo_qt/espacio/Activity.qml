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
    ColumnLayout {
        visible: section.extensions
        Layout.fillWidth: true
        spacing: 12
        RowLayout {
            Caption {
                Layout.fillWidth: true
                text: "Impresión de tickets"
                font.weight: Font.DemiBold
            }
            ActionButton {
                enabled: !printing.error
                text: printing.enabled ? "Desactivar impresión" : "Autorizar y activar"
                primary: !printing.enabled
                onClicked: printing.enabled = !printing.enabled
            }
        }
        Caption {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            elide: Text.ElideNone
            muted: true
            text: printing.error || "Permisos para leer el ticket seleccionado y usar la impresora. Abre Ventas → Consultar para imprimir."
        }
        Caption {
            text: "Formato de impresión"
        }
        Flow {
            Layout.fillWidth: true
            spacing: 8
            Repeater {
                model: printing.formats
                ActionButton {
                    required property string modelData
                    text: modelData
                    selected: printing.format === modelData
                    onClicked: printing.format = modelData
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
    GroupList {
        visible: !section.extensions
        Layout.fillWidth: true
        Layout.fillHeight: true
        model: section.extensions ? [] : pos.events
        emptyText: "Sin actividad"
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
