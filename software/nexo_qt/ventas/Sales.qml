import QtQuick
import QtCore
import QtQuick.Layouts
import QtQuick.Controls.Basic

ColumnLayout {
    id: salesPage
    Settings {
        id: business
        category: "Negocio"
        property string name
        property string nit
    }
    readonly property bool consulting: bar.current !== 0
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
        tabs: ["Venta", "Consultar", "Cambios"]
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
    History {
        visible: bar.current === 2
        manageReversals: true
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
                    if (action === "Cobrar") {
                        const latest = pos.operations.find(op => op.kind === "Venta" && op.state === "Finalizada");
                        if (latest) {
                            afterSale.sale = latest;
                            afterSale.lines = pos.lines(latest.id).filter(line => !line.origin);
                            afterSaleError.text = "";
                            printCheck.checked = printing.enabled;
                            afterSale.open();
                        }
                    }
                }
            }
        }
    }
    Panel {
        id: afterSale
        width: Math.min(win.width - 32, 460 + win.growth * 3)
        property var sale: ({})
        property var lines: []
        ColumnLayout {
            width: parent.width
            spacing: 14
            Caption {
                text: "Comprobante de venta"
                font.pixelSize: win.headingSize
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: ticketPreview.implicitHeight + 32
                radius: 12
                color: win.solidColor
                border.color: win.fill
                border.width: 1
                ColumnLayout {
                    id: ticketPreview
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 8
                    Caption {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: business.name || "NEXO"
                        font.pixelSize: win.navigationSize
                        font.weight: Font.DemiBold
                    }
                    Caption {
                        visible: business.nit.length > 0
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        muted: true
                        font.pixelSize: win.detailSize
                        text: "NIT " + business.nit
                    }
                    Caption {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        muted: true
                        font.pixelSize: win.detailSize
                        text: (afterSale.sale.id ? "Ticket #" + afterSale.sale.id + " · " : "") + (afterSale.sale.time || "")
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: win.fill
                    }
                    ListView {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.min(contentHeight, 220)
                        clip: true
                        spacing: 6
                        model: afterSale.lines
                        ScrollBar.vertical: ScrollBar {}
                        delegate: RowLayout {
                            required property var modelData
                            width: ListView.view.width
                            spacing: 8
                            Caption {
                                Layout.fillWidth: true
                                font.pixelSize: win.detailSize
                                text: modelData.qty + " × " + modelData.name
                            }
                            Caption {
                                font.pixelSize: win.detailSize
                                font.weight: Font.Medium
                                text: win.money(modelData.price * modelData.qty)
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: win.fill
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Caption {
                            Layout.fillWidth: true
                            text: "Total"
                            font.pixelSize: win.navigationSize
                            font.weight: Font.DemiBold
                        }
                        Caption {
                            text: win.money(afterSale.sale.total || 0)
                            font.pixelSize: win.navigationSize
                            font.weight: Font.DemiBold
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Caption {
                            Layout.fillWidth: true
                            muted: true
                            font.pixelSize: win.detailSize
                            text: "Efectivo recibido"
                        }
                        Caption {
                            muted: true
                            font.pixelSize: win.detailSize
                            text: win.money(afterSale.sale.paid || 0)
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Caption {
                            Layout.fillWidth: true
                            muted: true
                            font.pixelSize: win.detailSize
                            text: "Cambio"
                        }
                        Caption {
                            muted: true
                            font.pixelSize: win.detailSize
                            text: win.money((afterSale.sale.paid || 0) - (afterSale.sale.total || 0))
                        }
                    }
                }
            }
            Caption {
                id: afterSaleError
                visible: text.length > 0
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: win.red
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                CheckBox {
                    id: printCheck
                    visible: printing.enabled
                    checked: printing.enabled
                    text: "Imprimir"
                    indicator: Rectangle {
                        implicitWidth: 22
                        implicitHeight: 22
                        x: printCheck.leftPadding
                        y: parent.height / 2 - height / 2
                        radius: 6
                        color: printCheck.checked ? win.accent : "transparent"
                        border.color: printCheck.checked || printCheck.visualFocus ? win.accent : win.secondary
                        border.width: 2
                        Caption {
                            anchors.centerIn: parent
                            visible: printCheck.checked
                            text: "✓"
                            color: "white"
                            font.pixelSize: 14
                            font.weight: Font.Bold
                        }
                    }
                    contentItem: Caption {
                        text: printCheck.text
                        font.pixelSize: win.controlSize
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: printCheck.indicator.width + printCheck.spacing
                    }
                }
                Item {
                    Layout.fillWidth: true
                }
                ActionButton {
                    text: "Finalizar"
                    primary: true
                    onClicked: {
                        if (printing.enabled && printCheck.checked) {
                            const err = printing.print(afterSale.sale, afterSale.lines);
                            if (err) {
                                afterSaleError.text = err;
                                return;
                            }
                        }
                        afterSale.close();
                    }
                }
            }
        }
    }
}
