pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

ColumnLayout {
    id: history
    property bool manageReversals: false
    spacing: 12
    readonly property var operations: pos.operations
    property var operation: ({})
    property var lines: []
    readonly property bool sale: operation.kind === "Venta"

    function matches(item, query) {
        const term = query.trim().toLowerCase();
        if (!term)
            return true;
        if (term.startsWith("#"))
            return String(item.id) === term.slice(1);
        return String(item.id) === term || (item.names + " " + (item.codes || "")).toLowerCase().includes(term);
    }

    function refresh() {
        const ticket = pos.lines(operation.id);
        lines = ticket.filter(line => sale ? !line.origin : line.id === operation.line || line.id === operation.replacement);
    }

    Connections {
        target: pos
        function onChanged() {
            if (detailPanel.opened)
                history.refresh();
        }
    }

    Field {
        id: query
        Layout.fillWidth: true
        placeholderText: history.manageReversals ? "ID del ticket o producto vendido" : "ID del ticket, producto vendido o devuelto"
    }
    GroupList {
        Layout.fillWidth: true
        Layout.fillHeight: true
        emptyText: query.text.trim() ? "Sin coincidencias" : (history.manageReversals ? "Sin ventas finalizadas" : "Sin operaciones registradas")
        model: history.operations.filter(item => (!history.manageReversals || (item.kind === "Venta" && item.state === "Finalizada")) && history.matches(item, query.text))
        delegate: Entry {
            required property var modelData
            text: modelData.kind + " · #" + modelData.id + " · " + modelData.names
            detail: modelData.time + (modelData.state ? " · " + modelData.state : "")
            status: win.money(modelData.total)
            rowAction: width >= 560 ? (history.manageReversals ? "Gestionar" : "Detalle") : ""
            onClicked: {
                printError.text = "";
                history.operation = modelData;
                history.refresh();
                win.dismissNotice();
                detailPanel.open();
            }
        }
    }

    component Cells: RowLayout {
        id: columnsRow
        property var values
        property bool heading: false
        spacing: 12
        Repeater {
            model: columnsRow.values
            Caption {
                required property int index
                required property string modelData
                text: modelData
                font.pixelSize: columnsRow.heading ? 16 : 18
                font.weight: columnsRow.heading ? Font.DemiBold : Font.Normal
                muted: columnsRow.heading
                Layout.fillWidth: true
                Layout.preferredWidth: 1000 * ((columnsRow.values.length === 5 ? [0.30, 0.13, 0.19, 0.20, 0.18] : [0.42, 0.15, 0.21, 0.22]))[index]
                horizontalAlignment: index === columnsRow.values.length - 1 ? Text.AlignRight : Text.AlignLeft
                ToolTip.visible: truncated && hover.hovered
                ToolTip.text: text
                HoverHandler {
                    id: hover
                }
            }
        }
    }

    Panel {
        id: detailPanel
        width: Math.min(win.width - 32, 1020)
        height: Math.min(win.height - 32, 720)
        ColumnLayout {
            anchors.fill: parent
            spacing: 12
            RowLayout {
                Caption {
                    Layout.fillWidth: true
                    text: history.operation.id ? history.operation.kind + " · Ticket #" + history.operation.id : ""
                    font.weight: Font.DemiBold
                    font.pixelSize: 23
                }
                ActionButton {
                    visible: !history.manageReversals && printing.enabled
                    text: printing.button
                    onClicked: printError.text = printing.print(history.operation, history.lines)
                }
                ActionButton {
                    text: "Cerrar"
                    onClicked: detailPanel.close()
                }
            }
            Caption {
                Layout.fillWidth: true
                muted: true
                text: (history.operation.time || "") + (history.sale ? " · " + history.operation.state : "")
            }
            Caption {
                id: printError
                visible: text.length > 0
                Layout.fillWidth: true
                wrapMode: Text.Wrap
            }
            Cells {
                Layout.fillWidth: true
                Layout.leftMargin: 17
                Layout.rightMargin: 17
                heading: true
                values: history.manageReversals ? ["Producto", "Cantidad", "Precio unit.", "Importe", "Acción"] : ["Producto", "Cantidad", "Precio unit.", "Importe"]
            }
            GroupList {
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: history.lines
                delegate: ItemDelegate {
                    id: row
                    required property var modelData
                    readonly property bool incoming: !history.sale && modelData.id === history.operation.line
                    readonly property int units: incoming ? history.operation.qty : modelData.qty
                    width: ListView.view.width
                    height: 54
                    horizontalPadding: 12
                    text: modelData.name
                    enabled: history.manageReversals && !incoming && history.operation.state !== "Cancelada" && modelData.qty > modelData.returned
                    Accessible.name: cells.values.join(", ")
                    Keys.onReturnPressed: click()
                    background: Rectangle {
                        color: row.hovered && row.enabled ? win.selection : "transparent"
                        radius: 8
                        border.width: row.visualFocus ? 2 : 0
                        border.color: win.accent
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: win.fill
                        }
                    }
                    contentItem: Cells {
                        id: cells
                        values: history.manageReversals ? [row.modelData.name, String(row.units), win.money(row.modelData.price), win.money(row.modelData.price * row.units * (row.incoming ? -1 : 1)), row.enabled ? "Gestionar" : "—"] : [row.modelData.name, String(row.units), win.money(row.modelData.price), win.money(row.modelData.price * row.units * (row.incoming ? -1 : 1))]
                    }
                    onClicked: {
                        reversal.line = modelData;
                        reversal.exchange = false;
                        reversal.other = ({});
                        reversal.open();
                    }
                }
            }
            Caption {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: (history.sale && history.operation.state === "Finalizada" ? "Recibido " + win.money(history.operation.paid) + " · Cambio " + win.money(history.operation.paid - history.operation.total) + " · " : "") + "Total " + win.money(history.operation.total || 0)
            }
        }
    }
    Panel {
        id: reversal
        property var line: ({})
        property var other: ({})
        property bool exchange: false
        property double delta: (other.price || 0) - (line.price || 0)
        ColumnLayout {
            width: parent.width
            spacing: 12
            Caption {
                text: "1 × " + (reversal.line.name || "")
                font.pixelSize: 20
                Layout.fillWidth: true
            }
            Row {
                spacing: 6
                ActionButton {
                    text: "Devolución"
                    selected: !reversal.exchange
                    onClicked: {
                        reversal.exchange = false;
                        reversal.other = ({});
                    }
                }
                ActionButton {
                    text: "Cambio"
                    selected: reversal.exchange
                    onClicked: reversal.exchange = true
                }
            }
            GroupList {
                Layout.fillWidth: true
                Layout.preferredHeight: 180
                visible: reversal.exchange
                model: pos.products.filter(p => p.active && p.id !== reversal.line.product)
                emptyText: "Sin otros productos activos"
                delegate: Entry {
                    required property var modelData
                    text: modelData.name
                    detail: win.money(modelData.price) + (modelData.code ? " · " + modelData.code : "")
                    highlighted: reversal.other.id === modelData.id
                    onClicked: reversal.other = modelData
                }
            }
            Caption {
                visible: !reversal.exchange || !!reversal.other.id
                text: (reversal.delta > 0 ? "Cobrar " : "Reintegrar ") + win.money(Math.abs(reversal.delta))
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                ActionButton {
                    text: "Cancelar"
                    onClicked: reversal.close()
                }
                ActionButton {
                    text: reversal.exchange ? "Cambio" : "Devolución"
                    primary: true
                    enabled: !reversal.exchange || !!reversal.other.id
                    onClicked: pos.submit(text, {
                        line: reversal.line.id,
                        replacement: reversal.other.id || 0
                    })
                }
            }
        }
        Connections {
            target: pos
            function onCompleted(action, error) {
                if (!error)
                    reversal.close();
            }
        }
    }
}
