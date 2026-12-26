import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: inventoryPage
    property int selectedId: 0
    property var current: pos.products.find(p => p.id === selectedId) || ({})
    spacing: 14
    Toolbar {
        Layout.fillWidth: true
        action: "Registrar producto"
        onTriggered: form.start("Registrar")
    }
    Field {
        id: search
        Layout.fillWidth: true
        placeholderText: "Buscar por descripción o código"
    }
    RowLayout {
        spacing: 14
        GroupList {
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: pos.products.filter(p => win.matches(p, search.text))
            emptyText: "Sin productos"
            delegate: Entry {
                text: modelData.name
                detail: (modelData.code ? modelData.code + " · " : "") + win.money(modelData.price)
                status: modelData.active ? String(modelData.stock) + " ud." : "Inactivo"
                warning: modelData.stock < 0
                highlighted: modelData.id === inventoryPage.selectedId
                onClicked: inventoryPage.selectedId = modelData.id
            }
        }
        Card {
            Layout.preferredWidth: win.panelWidth
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8
                Caption {
                    text: current.name || "Selecciona un producto"
                    font.pixelSize: win.navigationSize
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                }
                Caption {
                    visible: !!current.code
                    text: current.code || ""
                    muted: true
                    Layout.fillWidth: true
                }
                Caption {
                    text: current.id ? win.money(current.price) + " · " + current.stock + " ud." : ""
                }
                Repeater {
                    model: current.active ? ["Modificar", "Registrar entrada", "Registrar salida", "Ajustar existencias", "Desactivar"] : (current.id ? ["Reactivar"] : [])
                    ActionButton {
                        Layout.fillWidth: true
                        text: modelData
                        danger: text === "Desactivar"
                        primary: text === "Reactivar"
                        onClicked: {
                            if (text === "Modificar")
                                form.start(text, current);
                            else {
                                movement.operation = text;
                                qty.clear();
                                movement.open();
                                if (qty.visible) qty.forceActiveFocus();
                            }
                        }
                    }
                }
                Item {
                    Layout.fillHeight: true
                }
            }
        }
    }
    ProductForm {
        id: form
    }
    Panel {
        id: movement
        property string operation
        ColumnLayout {
            width: parent.width
            spacing: 12
            Caption {
                text: movement.operation
                font.pixelSize: 20
            }
            Caption {
                text: current.name || ""
                Layout.fillWidth: true
            }
            Field {
                id: qty
                Layout.fillWidth: true
                visible: movement.operation !== "Desactivar" && movement.operation !== "Reactivar"
                placeholderText: movement.operation === "Ajustar existencias" ? "Nuevas existencias" : "Unidades"
                validator: RegularExpressionValidator {
                    regularExpression: /[0-9]{1,8}/
                }
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                ActionButton {
                    text: "Cancelar"
                    onClicked: movement.close()
                }
                ActionButton {
                    text: movement.operation
                    danger: text === "Desactivar"
                    primary: !danger
                    enabled: !qty.visible || qty.acceptableInput
                    onClicked: pos.submit(text, {
                        id: current.id,
                        qty: Number(qty.text)
                    })
                }
            }
        }
        Connections {
            target: pos
            function onCompleted(action, error) {
                if (!error && action === movement.operation)
                    movement.close();
            }
        }
    }
}
