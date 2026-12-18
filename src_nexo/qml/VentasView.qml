import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    // 0: Venta, 1: Devolución, 2: Consulta, 3: Historial
    required property int submodulo

    signal irAInventarioIngreso()

    readonly property bool esDevolucion: submodulo === 1

    function tonoTipoOperacion(tipo) {
        if (tipo === "Venta") return "accent"
        if (tipo === "Devolucion") return "warning"
        if (tipo === "Ingreso") return "success"
        if (tipo === "Actualizacion") return "neutral"
        return "neutral"
    }

    function etiquetaTipoOperacion(tipo) {
        if (tipo === "Devolucion") return qsTr("Devolución")
        if (tipo === "Actualizacion") return qsTr("Actualización")
        return tipo
    }

    // Sin banners invasivos (REQ-3): solo limpiamos el campo de venta origen tras confirmar devolución
    Connections {
        target: ventasController
        function onOperacionConfirmada(idOperacion) {
            if (root.esDevolucion) {
                campoIdVentaOrigen.text = ""
            }
        }
    }

    StackLayout {
        anchors.fill: parent
        currentIndex: (root.submodulo === 0 || root.submodulo === 1) ? 0
                      : (root.submodulo === 2 ? 1 : 2)

        // ─────────────── 0 y 1: Venta / Devolución ───────────────
        RowLayout {
            spacing: Theme.colSpacing

            // Columna izquierda: catálogo de productos (pasa por debajo de la barra superior)
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Flickable {
                    id: scrollProductos
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: prodCol.implicitHeight + Theme.contentTopMargin + 24
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: prodCol
                        x: 18
                        y: Theme.contentTopMargin
                        width: Math.max(0, scrollProductos.width - 18)
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            NexoInput {
                                id: campoBusquedaVenta
                                Layout.fillWidth: true
                                placeholderText: qsTr("Buscar producto por descripción o ID…")
                                onTextChanged: ventasController.buscar(text)
                            }

                            StatusChip {
                                text: listaProductosVenta.count + (listaProductosVenta.count === 1 ? qsTr(" producto") : qsTr(" productos"))
                                tone: "neutral"
                            }
                        }

                        // Lista agrupada opaca (sección 6)
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: listaProductosVenta.count > 0 ? prodListCol.implicitHeight : 164
                            radius: Theme.radiusCard
                            color: Theme.card
                            clip: true

                            ColumnLayout {
                                id: prodListCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                visible: listaProductosVenta.count > 0
                                spacing: 0

                                Repeater {
                                    id: listaProductosVenta
                                    model: productosModel

                                    delegate: Item {
                                        id: prodRow
                                        required property int idTabla
                                        required property string idProducto
                                        required property string descripcion
                                        required property string marca
                                        required property double peso
                                        required property double precio
                                        required property int index

                                        Layout.fillWidth: true
                                        implicitHeight: 56

                                        Rectangle {
                                            anchors.fill: parent
                                            color: prodRowMouse.containsMouse ? Theme.fill : "transparent"
                                            Behavior on color {
                                                enabled: !Theme.reducirMovimiento
                                                ColorAnimation { duration: Theme.animFast }
                                            }
                                        }

                                        // Separador 0,5 px con sangría 14 px
                                        Rectangle {
                                            visible: prodRow.index > 0
                                            anchors.top: parent.top
                                            anchors.left: parent.left
                                            anchors.leftMargin: 14
                                            anchors.right: parent.right
                                            height: 1 / Math.max(1, Screen.devicePixelRatio)
                                            color: Theme.sep
                                        }

                                        MouseArea {
                                            id: prodRowMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            acceptedButtons: Qt.NoButton
                                        }

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 14
                                            anchors.rightMargin: 12
                                            anchors.topMargin: 9
                                            anchors.bottomMargin: 9
                                            spacing: 10

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2

                                                Text {
                                                    text: prodRow.descripcion + (prodRow.marca.length > 0 ? " · " + prodRow.marca : "")
                                                    font.pixelSize: 13
                                                    font.weight: Font.Medium
                                                    color: Theme.lab
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }

                                                Text {
                                                    text: (prodRow.idProducto.length > 0 ? prodRow.idProducto : ("#" + prodRow.idTabla))
                                                          + " · " + Theme.formatoCOP(prodRow.precio)
                                                          + (prodRow.peso > 0 ? " · " + prodRow.peso.toFixed(2) + " kg" : "")
                                                    font.pixelSize: 12
                                                    font.weight: Font.Normal
                                                    font.features: ({ "tnum": 1 })
                                                    color: Theme.lab2
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }
                                            }

                                            // Botón circular "+" de 32 px (sección 4 y 6)
                                            NexoButton {
                                                variant: "circle"
                                                text: "+"
                                                accessibleName: qsTr("Agregar ") + prodRow.descripcion
                                                onClicked: ventasController.agregarItem(
                                                    prodRow.idTabla,
                                                    prodRow.descripcion,
                                                    1,
                                                    prodRow.precio
                                                )
                                            }
                                        }
                                    }
                                }
                            }

                            // Estado vacío
                            ColumnLayout {
                                anchors.centerIn: parent
                                visible: listaProductosVenta.count === 0
                                spacing: 10

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: campoBusquedaVenta.text.length > 0
                                          ? qsTr("No se encontraron productos para esa búsqueda.")
                                          : qsTr("No hay productos registrados en el inventario.")
                                    font.pixelSize: 13
                                    font.weight: Font.Normal
                                    color: Theme.lab2
                                }

                                NexoButton {
                                    visible: campoBusquedaVenta.text.length === 0
                                    Layout.alignment: Qt.AlignHCenter
                                    variant: "neutral"
                                    text: qsTr("Ir a Inventario")
                                    onClicked: root.irAInventarioIngreso()
                                }
                            }
                        }
                    }
                }
            }

            // Columna derecha: Ticket de venta / devolución (opaco, ancho 250–260, sección 4 y 6)
            Item {
                Layout.preferredWidth: 264
                Layout.fillHeight: true
                Layout.rightMargin: 16

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.topMargin: Theme.contentTopMargin
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 18
                    radius: Theme.radiusCard
                    color: Theme.card

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                Layout.fillWidth: true
                                text: root.esDevolucion ? qsTr("Ticket de devolución") : qsTr("Ticket de venta")
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                color: Theme.lab
                                elide: Text.ElideRight
                            }

                            NexoButton {
                                visible: ventasController.items.length > 0
                                variant: "row"
                                text: qsTr("Limpiar")
                                onClicked: ventasController.limpiarItems()
                            }
                        }

                        // Campo exclusivo de Devolución
                        ColumnLayout {
                            visible: root.esDevolucion
                            Layout.fillWidth: true
                            spacing: 5

                            Text {
                                text: qsTr("Venta de origen")
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: Theme.lab2
                            }

                            NexoInput {
                                id: campoIdVentaOrigen
                                Layout.fillWidth: true
                                placeholderText: qsTr("Ej. VENTA-1")
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        // Líneas del ticket
                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            ListView {
                                id: listaTicket
                                anchors.fill: parent
                                clip: true
                                spacing: 0
                                model: ventasController.items

                                delegate: Item {
                                    width: ListView.view.width
                                    height: 60

                                    Rectangle {
                                        visible: index > 0
                                        anchors.top: parent.top
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        height: 1 / Math.max(1, Screen.devicePixelRatio)
                                        color: Theme.sep
                                    }

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.topMargin: 8
                                        anchors.bottomMargin: 8
                                        spacing: 4

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 6

                                            Text {
                                                Layout.fillWidth: true
                                                text: modelData.cantidad + " × " + modelData.descripcion
                                                font.pixelSize: 13
                                                font.weight: Font.Medium
                                                color: Theme.lab
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                text: Theme.formatoCOP(modelData.subtotal)
                                                font.pixelSize: 13
                                                font.weight: Font.Medium
                                                font.features: ({ "tnum": 1 })
                                                color: Theme.lab
                                            }
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 6

                                            Text {
                                                Layout.fillWidth: true
                                                text: Theme.formatoCOP(modelData.precioUnitario) + qsTr(" c/u")
                                                font.pixelSize: 11
                                                font.weight: Font.Normal
                                                font.features: ({ "tnum": 1 })
                                                color: Theme.lab2
                                            }

                                            NexoButton {
                                                variant: "row"
                                                implicitWidth: 26
                                                implicitHeight: 22
                                                leftPadding: 0
                                                rightPadding: 0
                                                text: "−"
                                                accessibleName: qsTr("Reducir cantidad")
                                                onClicked: ventasController.cambiarCantidadItem(index, -1)
                                            }

                                            NexoButton {
                                                variant: "row"
                                                implicitWidth: 26
                                                implicitHeight: 22
                                                leftPadding: 0
                                                rightPadding: 0
                                                text: "+"
                                                accessibleName: qsTr("Aumentar cantidad")
                                                onClicked: ventasController.cambiarCantidadItem(index, 1)
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 16
                                visible: listaTicket.count === 0
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                                text: qsTr("Aún no hay productos. Agrega uno de la lista.")
                                font.pixelSize: 13
                                font.weight: Font.Normal
                                color: Theme.lab2
                            }
                        }

                        // Separador de 0,5 px y total en 22/600 con cifras tabulares (sección 3 y 6)
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: qsTr("Total")
                                font.pixelSize: 13
                                font.weight: Font.Medium
                                color: Theme.lab2
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: Theme.formatoCOP(ventasController.total)
                                font.pixelSize: 22
                                font.weight: Font.DemiBold
                                font.features: ({ "tnum": 1 })
                                color: Theme.lab
                            }
                        }

                        // En Devolución la barra superior oculta "Cobrar", por lo que el botón va aquí
                        NexoButton {
                            visible: root.esDevolucion
                            variant: "accent"
                            Layout.fillWidth: true
                            implicitHeight: 38
                            enabled: ventasController.items.length > 0
                            text: qsTr("Registrar devolución")
                            onClicked: ventasController.confirmarDevolucion(campoIdVentaOrigen.text)
                        }
                    }
                }
            }
        }

        // ─────────────── 2: Consulta de productos ───────────────
        Flickable {
            id: scrollConsulta
            contentWidth: width
            contentHeight: consultaCol.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: consultaCol
                x: 18
                y: Theme.contentTopMargin
                width: Math.max(0, scrollConsulta.width - 36)
                spacing: Theme.colSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text: qsTr("Consulta de productos")
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                        font.letterSpacing: -0.3
                        color: Theme.lab
                    }

                    Text {
                        text: qsTr("Busca por descripción o ID y registra la operación de consulta.")
                        font.pixelSize: 13
                        font.weight: Font.Normal
                        color: Theme.lab2
                    }
                }

                // Barra de búsqueda y registro en tarjeta opaca
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    radius: Theme.radiusCard
                    color: Theme.card

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 10

                        NexoInput {
                            id: campoConsulta
                            Layout.fillWidth: true
                            placeholderText: qsTr("Escribe descripción o ID y presiona Enter…")
                            onTextChanged: ventasController.buscar(text)
                            onAccepted: ventasController.confirmarConsulta(text)
                        }

                        NexoButton {
                            variant: "accent"
                            text: qsTr("Registrar consulta")
                            onClicked: ventasController.confirmarConsulta(campoConsulta.text)
                        }

                        NexoButton {
                            variant: "neutral"
                            text: qsTr("Limpiar")
                            onClicked: {
                                campoConsulta.text = ""
                                ventasController.buscar("")
                            }
                        }
                    }
                }

                // Lista agrupada opaca de coincidencias
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: listaConsulta.count > 0 ? consultaListCol.implicitHeight : 132
                    radius: Theme.radiusCard
                    color: Theme.card
                    clip: true

                    ColumnLayout {
                        id: consultaListCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        visible: listaConsulta.count > 0
                        spacing: 0

                        Repeater {
                            id: listaConsulta
                            model: productosModel

                            delegate: Item {
                                required property int idTabla
                                required property string idProducto
                                required property string descripcion
                                required property string marca
                                required property double peso
                                required property double precio
                                required property int index

                                Layout.fillWidth: true
                                implicitHeight: 54

                                Rectangle {
                                    visible: index > 0
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.leftMargin: 14
                                    anchors.right: parent.right
                                    height: 1 / Math.max(1, Screen.devicePixelRatio)
                                    color: Theme.sep
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 12
                                    anchors.topMargin: 9
                                    anchors.bottomMargin: 9
                                    spacing: 12

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Text {
                                            text: descripcion + (marca.length > 0 ? " · " + marca : "")
                                            font.pixelSize: 13
                                            font.weight: Font.Medium
                                            color: Theme.lab
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: "#" + idTabla
                                                  + (idProducto.length > 0 ? " · " + idProducto : qsTr(" · Sin ID"))
                                                  + " · " + peso.toFixed(2) + " kg"
                                            font.pixelSize: 12
                                            font.weight: Font.Normal
                                            font.features: ({ "tnum": 1 })
                                            color: Theme.lab2
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    Text {
                                        text: Theme.formatoCOP(precio)
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        font.features: ({ "tnum": 1 })
                                        color: Theme.lab
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: listaConsulta.count === 0
                        text: qsTr("No hay productos que coincidan con la consulta.")
                        font.pixelSize: 13
                        color: Theme.lab2
                    }
                }
            }
        }

        // ─────────────── 3: Historial (Registro General de Operaciones) ───────────────
        Flickable {
            id: scrollHistorial
            contentWidth: width
            contentHeight: historialCol.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: historialCol
                x: 18
                y: Theme.contentTopMargin
                width: Math.max(0, scrollHistorial.width - 36)
                spacing: Theme.colSpacing

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: qsTr("Registro general de operaciones")
                            font.pixelSize: 20
                            font.weight: Font.DemiBold
                            font.letterSpacing: -0.3
                            color: Theme.lab
                        }

                        Text {
                            text: qsTr("Resumen cronológico de operaciones confirmadas (ID, tipo, fecha y hora).")
                            font.pixelSize: 13
                            font.weight: Font.Normal
                            color: Theme.lab2
                        }
                    }

                    NexoButton {
                        variant: "neutral"
                        text: qsTr("Actualizar")
                        onClicked: ventasController.recargarHistorial()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: listaHistorial.count > 0 ? historialListCol.implicitHeight : 132
                    radius: Theme.radiusCard
                    color: Theme.card
                    clip: true

                    ColumnLayout {
                        id: historialListCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        visible: listaHistorial.count > 0
                        spacing: 0

                        Repeater {
                            id: listaHistorial
                            model: operacionesModel

                            delegate: Item {
                                required property string idOperacion
                                required property string tipo
                                required property string fecha
                                required property string hora
                                required property int index

                                Layout.fillWidth: true
                                implicitHeight: 48

                                Rectangle {
                                    visible: index > 0
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.leftMargin: 14
                                    anchors.right: parent.right
                                    height: 1 / Math.max(1, Screen.devicePixelRatio)
                                    color: Theme.sep
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 12
                                    spacing: 12

                                    Text {
                                        Layout.fillWidth: true
                                        text: idOperacion
                                        font.pixelSize: 13
                                        font.weight: Font.Medium
                                        font.features: ({ "tnum": 1 })
                                        color: Theme.lab
                                    }

                                    StatusChip {
                                        text: root.etiquetaTipoOperacion(tipo)
                                        tone: root.tonoTipoOperacion(tipo)
                                    }

                                    Text {
                                        Layout.preferredWidth: 88
                                        horizontalAlignment: Text.AlignRight
                                        text: fecha
                                        font.pixelSize: 12
                                        font.weight: Font.Normal
                                        font.features: ({ "tnum": 1 })
                                        color: Theme.lab2
                                    }

                                    Text {
                                        Layout.preferredWidth: 64
                                        horizontalAlignment: Text.AlignRight
                                        text: hora
                                        font.pixelSize: 12
                                        font.weight: Font.Normal
                                        font.features: ({ "tnum": 1 })
                                        color: Theme.lab2
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: listaHistorial.count === 0
                        text: qsTr("Aún no se han registrado operaciones.")
                        font.pixelSize: 13
                        color: Theme.lab2
                    }
                }
            }
        }
    }
}
