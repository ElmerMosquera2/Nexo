import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: salesPage
    readonly property bool consulting: bar.current === 1
    property var cart: []
    readonly property double total: cart.reduce((sum, p) => sum + p.price * p.qty, 0)
    function add(item, delta = 1) {
        let found = cart.find(p => p.id === item.id);
        if (found && found.qty + delta > 99999) {
            win.tell("Máximo 99.999 unidades por línea", true);
            return;
        }
        if (!found)
            cart = cart.concat([
                {
                    id: item.id,
                    name: item.name,
                    price: item.price,
                    qty: 1
                }
            ]);
        else
            cart = cart.map(p => p.id === item.id ? Object.assign({}, p, {
                    qty: p.qty + delta
                }) : p).filter(p => p.qty > 0);
    }
    function payment(charge) {
        confirm.charge = charge;
        cash.text = String(total);
        confirm.open();
        if (charge) {
            cash.forceActiveFocus();
            cash.selectAll();
        }
    }
    spacing: 14
    Toolbar {
        id: bar
        Layout.fillWidth: true
        tabs: ["Venta", "Consultar"]
        action: current === 0 ? "Cobrar" : ""
        onCurrentChanged: win.dismissNotice()
        available: cart.length > 0
        onTriggered: salesPage.payment(true)
    }
    RowLayout {
        visible: bar.current === 0
        spacing: 14
        ColumnLayout {
            spacing: 10
            Field {
                id: search
                Layout.fillWidth: true
                placeholderText: "Descripción o código"
                onAccepted: {
                    let p = catalog.model.find(p => p.code && p.code.toLowerCase() === text.trim().toLowerCase());
                    if (!p && catalog.model.length === 1)
                        p = catalog.model[0];
                    if (p) {
                        salesPage.add(p);
                        clear();
                    }
                }
            }
            GroupList {
                id: catalog
                Layout.fillWidth: true
                Layout.fillHeight: true
                emptyText: "Sin productos coincidentes"
                model: pos.products.filter(p => p.active && win.matches(p, search.text))
                delegate: Entry {
                    text: modelData.name
                    detail: win.money(modelData.price) + (modelData.code ? " · " + modelData.code : "")
                    rowAction: "+"
                    status: modelData.stock + " ud."
                    warning: modelData.stock <= 0
                    onClicked: salesPage.add(modelData)
                }
            }
            ActionButton {
                text: "Registro rápido"
                onClicked: quick.start(text, {
                    name: search.text
                })
            }
        }
        Card {
            Layout.preferredWidth: win.panelWidth
            Layout.fillHeight: true
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10
                Caption {
                    text: "Ticket"
                    font.pixelSize: win.navigationSize
                    font.weight: Font.DemiBold
                }
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: cart
                    Caption {
                        anchors.centerIn: parent
                        visible: !cart.length
                        width: parent.width
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                        text: "Agrega productos a la venta"
                        muted: true
                    }
                    delegate: ColumnLayout {
                        width: ListView.view.width
                        height: 76 + win.growth
                        Caption {
                            text: modelData.name
                            Layout.fillWidth: true
                        }
                        RowLayout {
                            Caption {
                                text: win.money(modelData.price * modelData.qty)
                                Layout.fillWidth: true
                            }
                            ActionButton {
                                text: "−"
                                Accessible.name: "Quitar unidad"
                                onClicked: salesPage.add(modelData, -1)
                            }
                            Caption {
                                text: modelData.qty
                            }
                            ActionButton {
                                text: "+"
                                Accessible.name: "Agregar unidad"
                                enabled: modelData.qty < 99999
                                onClicked: salesPage.add(modelData)
                            }
                        }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: win.fill
                }
                Caption {
                    text: "Total"
                    muted: true
                }
                Caption {
                    text: win.money(total)
                    font.pixelSize: win.headingSize + 4
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }
                ActionButton {
                    text: "Cancelar venta"
                    enabled: cart.length > 0
                    danger: true
                    Layout.fillWidth: true
                    onClicked: salesPage.payment(false)
                }
            }
        }
    }
    History {
        visible: bar.current === 1
    }
    ProductForm {
        id: quick
        onRegistered: item => {
            salesPage.add(item);
            search.clear();
        }
    }
    Panel {
        id: confirm
        property bool charge
        ColumnLayout {
            width: parent.width
            spacing: 12
            Caption {
                text: (confirm.charge ? "Cobrar" : "Cancelar venta") + " · " + win.money(total)
                font.pixelSize: 20
            }
            Caption {
                text: "Efectivo recibido"
                visible: confirm.charge
            }
            Field {
                id: cash
                visible: confirm.charge
                Layout.fillWidth: true
                placeholderText: "Pesos"
                validator: RegularExpressionValidator {
                    regularExpression: /[0-9]{1,15}/
                }
            }
            Caption {
                visible: confirm.charge
                text: Number(cash.text) >= total ? "Cambio " + win.money(Number(cash.text) - total) : "Faltan " + win.money(total - Number(cash.text))
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                ActionButton {
                    text: "Volver"
                    onClicked: confirm.close()
                }
                ActionButton {
                    text: confirm.charge ? "Cobrar" : "Cancelar venta"
                    primary: confirm.charge
                    danger: !primary
                    enabled: !confirm.charge || (cash.acceptableInput && Number(cash.text) >= total)
                    onClicked: pos.submit(text, {
                        cart: cart,
                        paid: Number(cash.text)
                    })
                }
            }
        }
        Connections {
            target: pos
            function onCompleted(action, error) {
                if (!error && (action === "Cobrar" || action === "Cancelar venta")) {
                    salesPage.cart = [];
                    confirm.close();
                    search.clear();
                }
            }
        }
    }
}
