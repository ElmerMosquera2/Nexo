import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    // 0: Catálogo, 1: Ingreso, 2: Actualización
    required property int submodulo

    signal cambiarSubmodulo(int nuevoSubmodulo)
    signal productoEnviadoAVenta(string descripcion)

    property int idTablaSeleccionado: 0

    function limpiarIngreso() {
        ingIdProducto.text = ""
        ingDescripcion.text = ""
        ingMarca.text = ""
        ingPeso.text = "0"
        ingPrecio.text = "0"
    }

    function limpiarActualizacion() {
        idTablaSeleccionado = 0
        actIdProducto.text = ""
        actDescripcion.text = ""
        actMarca.text = ""
        actPeso.text = "0"
        actPrecio.text = "0"
    }

    function cargarParaActualizar(idTabla, idProducto, descripcion, marca, peso, precio) {
        idTablaSeleccionado = idTabla
        actIdProducto.text = idProducto
        actDescripcion.text = descripcion
        actMarca.text = marca
        actPeso.text = peso.toString()
        actPrecio.text = precio.toString()
    }

    // Sin banners invasivos (REQ-3): solo limpiamos el formulario de ingreso al confirmarse
    Connections {
        target: inventarioController
        function onOperacionConfirmada(idOperacion) {
            if (root.submodulo === 1) {
                root.limpiarIngreso()
            }
        }
    }

    StackLayout {
        anchors.fill: parent
        currentIndex: root.submodulo

        // ─────────────── 0: Catálogo de productos (sin eliminación, VA-1) ───────────────
        Flickable {
            id: scrollCatalogo
            contentWidth: width
            contentHeight: catalogoCol.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: catalogoCol
                x: 18
                y: Theme.contentTopMargin
                width: Math.max(0, scrollCatalogo.width - 36)
                spacing: Theme.colSpacing

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: qsTr("Catálogo de productos")
                            font.pixelSize: Theme.fs20
                            font.weight: Font.DemiBold
                            font.letterSpacing: -0.3
                            color: Theme.lab
                        }

                        Text {
                            text: qsTr("Todas las operaciones son de escritura. Selecciona un producto para actualizar sus datos.")
                            font.pixelSize: Theme.fs13
                            font.weight: Font.Normal
                            color: Theme.lab2
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }

                    NexoButton {
                        variant: "accent"
                        text: qsTr("Registrar ingreso")
                        onClicked: root.cambiarSubmodulo(1)
                    }
                }

                // Lista agrupada opaca (sección 6)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: listaCatalogo.count > 0 ? catalogoListCol.implicitHeight : 160
                    radius: Theme.radiusCard
                    color: Theme.card
                    clip: true

                    ColumnLayout {
                        id: catalogoListCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        visible: listaCatalogo.count > 0
                        spacing: 0

                        Repeater {
                            id: listaCatalogo
                            model: productosModel

                            delegate: Item {
                                id: catRow
                                required property int idTabla
                                required property string idProducto
                                required property string descripcion
                                required property string marca
                                required property double peso
                                required property double precio
                                required property int index

                                Layout.fillWidth: true
                                implicitHeight: Math.max(58, catRowInner.implicitHeight + 18)

                                Rectangle {
                                    anchors.fill: parent
                                    color: catHover.containsMouse ? Theme.fill : "transparent"
                                    Behavior on color {
                                        enabled: !Theme.reducirMovimiento
                                        ColorAnimation { duration: Theme.animFast }
                                    }
                                }

                                Rectangle {
                                    visible: catRow.index > 0
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.leftMargin: 14
                                    anchors.right: parent.right
                                    height: 1 / Math.max(1, Screen.devicePixelRatio)
                                    color: Theme.sep
                                }

                                MouseArea {
                                    id: catHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.NoButton
                                }

                                RowLayout {
                                    id: catRowInner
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
                                            text: catRow.descripcion + (catRow.marca.length > 0 ? " · " + catRow.marca : "")
                                            font.pixelSize: Theme.fs13
                                            font.weight: Font.Medium
                                            color: Theme.lab
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: "#" + catRow.idTabla
                                                  + (catRow.idProducto.length > 0 ? " · " + catRow.idProducto : qsTr(" · Sin ID"))
                                                  + " · " + catRow.peso.toFixed(2) + " kg"
                                            font.pixelSize: Theme.fs12
                                            font.weight: Font.Normal
                                            font.features: ({ "tnum": 1 })
                                            color: Theme.lab2
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    Text {
                                        text: Theme.formatoCOP(catRow.precio)
                                        font.pixelSize: Theme.fs13
                                        font.weight: Font.DemiBold
                                        font.features: ({ "tnum": 1 })
                                        color: Theme.lab
                                    }

                                    NexoButton {
                                        variant: "row"
                                        text: qsTr("A venta")
                                        onClicked: {
                                            ventasController.agregarItem(
                                                catRow.idTabla,
                                                catRow.descripcion,
                                                1,
                                                catRow.precio
                                            )
                                            root.productoEnviadoAVenta(catRow.descripcion)
                                        }
                                    }

                                    NexoButton {
                                        variant: "rowAccent"
                                        text: qsTr("Actualizar")
                                        onClicked: {
                                            root.cargarParaActualizar(
                                                catRow.idTabla,
                                                catRow.idProducto,
                                                catRow.descripcion,
                                                catRow.marca,
                                                catRow.peso,
                                                catRow.precio
                                            )
                                            root.cambiarSubmodulo(2)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        visible: listaCatalogo.count === 0
                        spacing: 10

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: qsTr("Todavía no hay productos en el inventario.")
                            font.pixelSize: Theme.fs13
                            color: Theme.lab2
                        }

                        NexoButton {
                            Layout.alignment: Qt.AlignHCenter
                            variant: "neutral"
                            text: qsTr("Registrar primer ingreso")
                            onClicked: root.cambiarSubmodulo(1)
                        }
                    }
                }
            }
        }

        // ─────────────── 1: Registrar ingreso ───────────────
        Flickable {
            id: scrollIngreso
            contentWidth: width
            contentHeight: formIngresoCard.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Rectangle {
                id: formIngresoCard
                x: Math.round((scrollIngreso.width - width) / 2)
                y: Theme.contentTopMargin
                width: Math.min(540, scrollIngreso.width - 36)
                implicitHeight: formIngresoCol.implicitHeight + 36
                radius: Theme.radiusCard
                color: Theme.card

                ColumnLayout {
                    id: formIngresoCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 18
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: qsTr("Registrar ingreso de producto")
                            font.pixelSize: Theme.fs20
                            font.weight: Font.DemiBold
                            font.letterSpacing: -0.3
                            color: Theme.lab
                        }

                        Text {
                            text: qsTr("El ID de producto es opcional (por ejemplo, legumbres o productos a granel).")
                            font.pixelSize: Theme.fs13
                            font.weight: Font.Normal
                            color: Theme.lab2
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                        color: Theme.sep
                    }

                    Text { text: qsTr("ID de producto (opcional)"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: ingIdProducto
                        Layout.fillWidth: true
                        placeholderText: qsTr("Ej. SKU-001 (dejar vacío si no aplica)")
                    }

                    Text { text: qsTr("Descripción"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: ingDescripcion
                        Layout.fillWidth: true
                        placeholderText: qsTr("Nombre o descripción del producto")
                    }

                    Text { text: qsTr("Marca"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: ingMarca
                        Layout.fillWidth: true
                        placeholderText: qsTr("Marca")
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 5
                            Text { text: qsTr("Peso (kg)"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                            NexoInput {
                                id: ingPeso
                                Layout.fillWidth: true
                                text: "0"
                                inputMethodHints: Qt.ImhFormattedNumbersOnly
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 5
                            Text { text: qsTr("Precio (COP)"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                            NexoInput {
                                id: ingPrecio
                                Layout.fillWidth: true
                                text: "0"
                                inputMethodHints: Qt.ImhFormattedNumbersOnly
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        spacing: 10

                        NexoButton {
                            variant: "accent"
                            Layout.fillWidth: true
                            implicitHeight: 38
                            text: qsTr("Registrar ingreso")
                            onClicked: {
                                inventarioController.ingresar({
                                    "idProducto": ingIdProducto.text,
                                    "descripcion": ingDescripcion.text,
                                    "marca": ingMarca.text,
                                    "peso": parseFloat(ingPeso.text),
                                    "precio": parseFloat(ingPrecio.text)
                                })
                            }
                        }

                        NexoButton {
                            variant: "neutral"
                            implicitHeight: 38
                            text: qsTr("Limpiar")
                            onClicked: root.limpiarIngreso()
                        }
                    }
                }
            }
        }

        // ─────────────── 2: Actualización de producto ───────────────
        RowLayout {
            spacing: Theme.colSpacing

            // Columna izquierda: selector de productos (ancho adaptable a fuente)
            Item {
                Layout.preferredWidth: Math.round(264 * Math.max(1.0, Theme.escalaFuente * 0.92))
                Layout.fillHeight: true
                Layout.leftMargin: 18

                Flickable {
                    id: scrollSelAct
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: selCol.implicitHeight + Theme.contentTopMargin + 24
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: selCol
                        y: Theme.contentTopMargin
                        width: scrollSelAct.width
                        spacing: 10

                        Text {
                            text: qsTr("Seleccionar producto")
                            font.pixelSize: Theme.fs15
                            font.weight: Font.DemiBold
                            color: Theme.lab
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: listaActualizar.count > 0 ? selListCol.implicitHeight : 112
                            radius: Theme.radiusCard
                            color: Theme.card
                            clip: true

                            ColumnLayout {
                                id: selListCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                visible: listaActualizar.count > 0
                                spacing: 0

                                Repeater {
                                    id: listaActualizar
                                    model: productosModel

                                    delegate: Item {
                                        id: selRow
                                        required property int idTabla
                                        required property string idProducto
                                        required property string descripcion
                                        required property string marca
                                        required property double peso
                                        required property double precio
                                        required property int index

                                        readonly property bool seleccionado: root.idTablaSeleccionado === idTabla

                                        Layout.fillWidth: true
                                        implicitHeight: Math.max(54, selRowInner.implicitHeight + 16)
                                        activeFocusOnTab: true
                                        Accessible.role: Accessible.ListItem
                                        Accessible.name: descripcion
                                        Keys.onReturnPressed: root.cargarParaActualizar(idTabla, idProducto, descripcion, marca, peso, precio)
                                        Keys.onSpacePressed: root.cargarParaActualizar(idTabla, idProducto, descripcion, marca, peso, precio)

                                        Rectangle {
                                            visible: selRow.index > 0
                                            anchors.top: parent.top
                                            anchors.left: parent.left
                                            anchors.leftMargin: 14
                                            anchors.right: parent.right
                                            height: 1 / Math.max(1, Screen.devicePixelRatio)
                                            color: Theme.sep
                                        }

                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            radius: Theme.radiusNavRow
                                            color: selRow.seleccionado
                                                   ? Theme.selectionBg
                                                   : (selMouse.containsMouse ? Theme.fill : "transparent")
                                            border.width: selRow.activeFocus ? 2 : 0
                                            border.color: Theme.accent
                                        }

                                        ColumnLayout {
                                            id: selRowInner
                                            anchors.fill: parent
                                            anchors.leftMargin: 14
                                            anchors.rightMargin: 12
                                            anchors.topMargin: 8
                                            anchors.bottomMargin: 8
                                            spacing: 2

                                            Text {
                                                text: selRow.descripcion
                                                font.pixelSize: Theme.fs13
                                                font.weight: Font.Medium
                                                color: selRow.seleccionado ? Theme.accent : Theme.lab
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: (selRow.idProducto.length > 0 ? selRow.idProducto : ("#" + selRow.idTabla))
                                                      + " · " + Theme.formatoCOP(selRow.precio)
                                                font.pixelSize: Theme.fs11
                                                font.weight: Font.Normal
                                                font.features: ({ "tnum": 1 })
                                                color: Theme.lab2
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                        }

                                        MouseArea {
                                            id: selMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                selRow.forceActiveFocus()
                                                root.cargarParaActualizar(
                                                    selRow.idTabla,
                                                    selRow.idProducto,
                                                    selRow.descripcion,
                                                    selRow.marca,
                                                    selRow.peso,
                                                    selRow.precio
                                                )
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: listaActualizar.count === 0
                                text: qsTr("No hay productos disponibles.")
                                font.pixelSize: Theme.fs13
                                color: Theme.lab2
                            }
                        }
                    }
                }
            }

            // Columna derecha: formulario de actualización
            Flickable {
                id: scrollFormAct
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.rightMargin: 18
                contentWidth: width
                contentHeight: formActCard.implicitHeight + Theme.contentTopMargin + 24
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Rectangle {
                    id: formActCard
                    y: Theme.contentTopMargin
                    width: scrollFormAct.width
                    implicitHeight: root.idTablaSeleccionado > 0 ? formActCol.implicitHeight + 36 : 200
                    radius: Theme.radiusCard
                    color: Theme.card

                    Text {
                        anchors.centerIn: parent
                        width: parent.width - 36
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        visible: root.idTablaSeleccionado === 0
                        text: qsTr("Selecciona un producto de la lista izquierda para actualizar sus datos.")
                        font.pixelSize: Theme.fs13
                        color: Theme.lab2
                    }

                    ColumnLayout {
                        id: formActCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 18
                        visible: root.idTablaSeleccionado > 0
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3

                            Text {
                                text: qsTr("Actualizar producto #") + root.idTablaSeleccionado
                                font.pixelSize: Theme.fs20
                                font.weight: Font.DemiBold
                                font.letterSpacing: -0.3
                                color: Theme.lab
                            }

                            Text {
                                text: qsTr("Cada actualización se registra de forma independiente en el historial.")
                                font.pixelSize: Theme.fs13
                                font.weight: Font.Normal
                                color: Theme.lab2
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        Text { text: qsTr("ID de producto (opcional)"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                        NexoInput {
                            id: actIdProducto
                            Layout.fillWidth: true
                            placeholderText: qsTr("Opcional")
                        }

                        Text { text: qsTr("Descripción"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                        NexoInput {
                            id: actDescripcion
                            Layout.fillWidth: true
                        }

                        Text { text: qsTr("Marca"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                        NexoInput {
                            id: actMarca
                            Layout.fillWidth: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5
                                Text { text: qsTr("Peso (kg)"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                                NexoInput {
                                    id: actPeso
                                    Layout.fillWidth: true
                                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 5
                                Text { text: qsTr("Precio (COP)"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                                NexoInput {
                                    id: actPrecio
                                    Layout.fillWidth: true
                                    inputMethodHints: Qt.ImhFormattedNumbersOnly
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.topMargin: 6
                            spacing: 10

                            NexoButton {
                                variant: "accent"
                                Layout.fillWidth: true
                                implicitHeight: 38
                                text: qsTr("Guardar actualización")
                                onClicked: {
                                    inventarioController.actualizar({
                                        "idTabla": root.idTablaSeleccionado,
                                        "idProducto": actIdProducto.text,
                                        "descripcion": actDescripcion.text,
                                        "marca": actMarca.text,
                                        "peso": parseFloat(actPeso.text),
                                        "precio": parseFloat(actPrecio.text)
                                    })
                                }
                            }

                            NexoButton {
                                variant: "neutral"
                                implicitHeight: 38
                                text: qsTr("Cancelar")
                                onClicked: root.limpiarActualizacion()
                            }
                        }
                    }
                }
            }
        }
    }
}
