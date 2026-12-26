import QtQuick
import QtQuick.Layouts

Panel {
    id: form
    property string operation
    property int productId
    signal registered(var product)
    function start(action, item = {}) {
        operation = action;
        productId = item.id || 0;
        description.text = item.name || "";
        code.text = item.code || "";
        price.text = item.price ? String(item.price) : "";
        stock.text = "0";
        open();
        description.forceActiveFocus();
    }
    Connections {
        target: pos
        function onCompleted(action, error, id) {
            if (!form.opened || error || action !== form.operation)
                return;
            form.close();
            if (action === "Registro rápido")
                form.registered(pos.products.find(p => p.id === id));
        }
    }
    ColumnLayout {
        width: parent.width
        spacing: 12
        Caption {
            text: form.operation + " · Producto"
            font.pixelSize: 20
        }
        Field {
            id: description
            Layout.fillWidth: true
            placeholderText: "Descripción"
        }
        Field {
            id: code
            visible: form.operation !== "Registro rápido"
            Layout.fillWidth: true
            placeholderText: "Código de barras (opcional)"
        }
        Caption {
            text: "Precio unitario"
        }
        Field {
            id: price
            Layout.fillWidth: true
            placeholderText: "Precio en pesos"
            validator: RegularExpressionValidator {
                regularExpression: /[0-9]{1,9}/
            }
        }
        Caption {
            text: "Existencias iniciales"
            visible: stock.visible
        }
        Field {
            id: stock
            Layout.fillWidth: true
            visible: form.operation === "Registrar"
            placeholderText: "Unidades"
            validator: RegularExpressionValidator {
                regularExpression: /[0-9]{1,8}/
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignRight
            ActionButton {
                text: "Cancelar"
                onClicked: form.close()
            }
            ActionButton {
                text: form.operation === "Modificar" ? "Modificar" : "Registrar"
                primary: true
                enabled: description.text.trim() !== "" && price.acceptableInput && Number(price.text) > 0 && stock.acceptableInput && isFinite(Number(stock.text))
                onClicked: pos.submit(form.operation, {
                    id: form.productId,
                    name: description.text,
                    code: code.text,
                    price: Number(price.text),
                    stock: Number(stock.text)
                })
            }
        }
    }
}
