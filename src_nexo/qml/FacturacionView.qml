import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    // 0: Emitir (sobre venta realizada), 1: Facturas, 2: Anulación, 3: Estilo
    required property int submodulo

    signal cambiarSubmodulo(int nuevoSubmodulo)
    signal solicitarImpresion(string idOperacion)
    signal emitirEImprimirSolicitado(string idVenta, string cliente, string doc, string contacto, string notas, bool imprimir)

    property string ventaSeleccionadaId: ""
    property var ventaSeleccionada: null
    property string facturaEditandoId: ""
    property bool imprimirAlEmitir: true

    function limpiarFormularioDatos() {
        ventaSeleccionadaId = ""
        ventaSeleccionada = null
        facturaEditandoId = ""
        campoClienteNombre.text = ""
        campoClienteDoc.text = ""
        campoClienteContacto.text = ""
        campoNotas.text = ""
    }

    function seleccionarVenta(ventaObj) {
        facturaEditandoId = ""
        ventaSeleccionadaId = ventaObj.idOperacion
        ventaSeleccionada = ventaObj
    }

    function cargarFacturaParaCompletar(idFactura, idVenta, nombre, doc, contacto, notas) {
        ventaSeleccionadaId = idVenta
        ventaSeleccionada = null
        facturaEditandoId = idFactura
        campoClienteNombre.text = nombre
        campoClienteDoc.text = doc
        campoClienteContacto.text = contacto
        campoNotas.text = notas
        cambiarSubmodulo(0)
    }

    function limpiarAnulacion() {
        campoFacturaAnular.text = ""
        campoMotivoAnulacion.text = ""
    }

    function nombreEstilo(idEstilo) {
        const lista = facturacionController.estilosDisponibles
        for (let i = 0; i < lista.length; i++) {
            if (lista[i].id === idEstilo) return lista[i].nombre
        }
        return qsTr("Ticket Universal")
    }

    Connections {
        target: facturacionController
        function onOperacionConfirmada(idOperacion) {
            if (idOperacion.startsWith("FACTURA-")) {
                root.limpiarFormularioDatos()
            } else if (idOperacion.startsWith("ANULACION-")) {
                root.limpiarAnulacion()
            }
        }
        function onFacturaCompletada() {
            root.limpiarFormularioDatos()
        }
    }

    StackLayout {
        anchors.fill: parent
        currentIndex: root.submodulo

        // ─────────────── 0: Emitir / Completar sobre una venta realizada ───────────────
        RowLayout {
            spacing: Theme.colSpacing

            // Izquierda: ventas realizadas (Facturación trabaja como unidad de Ventas)
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Flickable {
                    id: scrollVentasFact
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: ventasFactCol.implicitHeight + Theme.contentTopMargin + 24
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: ventasFactCol
                        x: 18
                        y: Theme.contentTopMargin
                        width: Math.max(0, scrollVentasFact.width - 18)
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Ventas realizadas")
                                    font.pixelSize: Theme.fs15
                                    font.weight: Font.DemiBold
                                    color: Theme.lab
                                }

                                Text {
                                    text: qsTr("Selecciona una venta para emitir su factura o agregar datos posteriores al cobro.")
                                    font.pixelSize: Theme.fs12
                                    color: Theme.lab2
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            NexoButton {
                                variant: "neutral"
                                text: qsTr("Actualizar")
                                onClicked: facturacionController.recargar()
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: listaVentasFact.count > 0 ? ventasFactListCol.implicitHeight : 148
                            radius: Theme.radiusCard
                            color: Theme.card
                            clip: true

                            ColumnLayout {
                                id: ventasFactListCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                visible: listaVentasFact.count > 0
                                spacing: 0

                                Repeater {
                                    id: listaVentasFact
                                    model: facturacionController.ventasRealizadas

                                    delegate: Item {
                                        required property var modelData
                                        required property int index
                                        readonly property bool seleccionada: root.facturaEditandoId.length === 0 && root.ventaSeleccionadaId === modelData.idOperacion

                                        Layout.fillWidth: true
                                        implicitHeight: Math.max(58, vfRowInner.implicitHeight + 18)

                                        Rectangle {
                                            visible: index > 0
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
                                            color: seleccionada
                                                   ? Theme.selectionBg
                                                   : (vfMouse.containsMouse ? Theme.fill : "transparent")
                                        }

                                        RowLayout {
                                            id: vfRowInner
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
                                                    text: modelData.idOperacion
                                                    font.pixelSize: Theme.fs13
                                                    font.weight: Font.Medium
                                                    font.features: ({ "tnum": 1 })
                                                    color: seleccionada ? Theme.accent : Theme.lab
                                                }

                                                Text {
                                                    text: modelData.fecha + " " + modelData.hora
                                                          + " · " + modelData.cantidadItems + qsTr(" productos")
                                                    font.pixelSize: Theme.fs12
                                                    font.features: ({ "tnum": 1 })
                                                    color: Theme.lab2
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }
                                            }

                                            Text {
                                                text: Theme.formatoCOP(modelData.total)
                                                font.pixelSize: Theme.fs13
                                                font.weight: Font.DemiBold
                                                font.features: ({ "tnum": 1 })
                                                color: Theme.lab
                                            }
                                        }

                                        MouseArea {
                                            id: vfMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.seleccionarVenta(modelData)
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 28
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                                visible: listaVentasFact.count === 0
                                text: qsTr("Aún no hay ventas realizadas. Cobra una venta en Ventas para facturarla aquí.")
                                font.pixelSize: Theme.fs13
                                color: Theme.lab2
                            }
                        }
                    }
                }
            }

            // Derecha: datos adicionales de facturación posteriores a la venta
            Flickable {
                id: scrollFormFact
                Layout.preferredWidth: Math.round(310 * Math.max(1.0, Theme.escalaFuente * 0.92))
                Layout.fillHeight: true
                Layout.rightMargin: 16
                contentWidth: width
                contentHeight: formFactCard.implicitHeight + Theme.contentTopMargin + 24
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Rectangle {
                    id: formFactCard
                    y: Theme.contentTopMargin
                    width: scrollFormFact.width
                    implicitHeight: formFactCol.implicitHeight + 28
                    radius: Theme.radiusCard
                    color: Theme.card

                    ColumnLayout {
                        id: formFactCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                Layout.fillWidth: true
                                text: root.facturaEditandoId.length > 0
                                      ? qsTr("Completar ") + root.facturaEditandoId
                                      : qsTr("Datos de facturación")
                                font.pixelSize: Theme.fs15
                                font.weight: Font.DemiBold
                                color: Theme.lab
                                elide: Text.ElideRight
                            }

                            NexoButton {
                                visible: root.ventaSeleccionadaId.length > 0 || root.facturaEditandoId.length > 0
                                variant: "row"
                                text: qsTr("Limpiar")
                                onClicked: root.limpiarFormularioDatos()
                            }
                        }

                        StatusChip {
                            visible: root.ventaSeleccionadaId.length > 0
                            text: qsTr("Sobre venta: ") + root.ventaSeleccionadaId
                            tone: "accent"
                        }

                        Text {
                            visible: root.ventaSeleccionadaId.length === 0 && root.facturaEditandoId.length === 0
                            text: qsTr("Selecciona una venta realizada en la lista izquierda para asociar datos adicionales de facturación.")
                            font.pixelSize: Theme.fs12
                            color: Theme.lab2
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        Text { text: qsTr("Cliente / Razón social"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                        NexoInput {
                            id: campoClienteNombre
                            Layout.fillWidth: true
                            placeholderText: qsTr("Consumidor final (si se deja vacío)")
                        }

                        Text { text: qsTr("NIT o documento"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                        NexoInput {
                            id: campoClienteDoc
                            Layout.fillWidth: true
                            placeholderText: qsTr("Opcional")
                        }

                        Text { text: qsTr("Contacto (teléfono, correo o dirección)"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                        NexoInput {
                            id: campoClienteContacto
                            Layout.fillWidth: true
                            placeholderText: qsTr("Información adicional posterior a la venta")
                        }

                        Text { text: qsTr("Notas adicionales de facturación"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                        NexoInput {
                            id: campoNotas
                            Layout.fillWidth: true
                            placeholderText: qsTr("Observaciones opcionales")
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Text {
                                text: qsTr("Estilo:")
                                font.pixelSize: Theme.fs12
                                color: Theme.lab2
                            }

                            StatusChip {
                                text: root.nombreEstilo(facturacionController.estiloSeleccionado)
                                tone: "neutral"
                            }
                        }

                        // Resumen de total de la venta seleccionada
                        RowLayout {
                            visible: root.ventaSeleccionada !== null
                            Layout.fillWidth: true

                            Text {
                                text: qsTr("Total de la venta")
                                font.pixelSize: Theme.fs12
                                color: Theme.lab2
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: root.ventaSeleccionada ? Theme.formatoCOP(root.ventaSeleccionada.total) : "$0"
                                font.pixelSize: Theme.fs17
                                font.weight: Font.DemiBold
                                font.features: ({ "tnum": 1 })
                                color: Theme.lab
                            }
                        }

                        // Casilla imprimir al emitir (marcada por defecto)
                        Item {
                            visible: root.facturaEditandoId.length === 0
                            Layout.fillWidth: true
                            implicitHeight: Math.max(32, impFactRow.implicitHeight + 6)
                            activeFocusOnTab: true
                            Accessible.role: Accessible.CheckBox
                            Accessible.name: qsTr("Imprimir factura al emitir")
                            Accessible.checked: root.imprimirAlEmitir
                            Keys.onSpacePressed: root.imprimirAlEmitir = !root.imprimirAlEmitir

                            RowLayout {
                                id: impFactRow
                                anchors.fill: parent
                                spacing: 8

                                Rectangle {
                                    Layout.preferredWidth: 18
                                    Layout.preferredHeight: 18
                                    radius: 5
                                    color: root.imprimirAlEmitir ? Theme.accent : "transparent"
                                    border.width: root.imprimirAlEmitir ? 0 : 1.5
                                    border.color: Theme.lab2

                                    NexoIcon {
                                        anchors.centerIn: parent
                                        visible: root.imprimirAlEmitir
                                        width: 12
                                        height: 12
                                        name: "check"
                                        color: Theme.accentText
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: qsTr("Imprimir factura al emitir")
                                    font.pixelSize: Theme.fs12
                                    font.weight: Font.Medium
                                    color: Theme.lab
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.imprimirAlEmitir = !root.imprimirAlEmitir
                            }
                        }

                        NexoButton {
                            variant: "accent"
                            Layout.fillWidth: true
                            enabled: root.facturaEditandoId.length > 0 || root.ventaSeleccionadaId.length > 0
                            text: root.facturaEditandoId.length > 0
                                  ? qsTr("Guardar datos adicionales")
                                  : qsTr("Emitir factura")
                            onClicked: {
                                if (root.facturaEditandoId.length > 0) {
                                    facturacionController.completarFactura(
                                        root.facturaEditandoId,
                                        campoClienteNombre.text,
                                        campoClienteDoc.text,
                                        campoClienteContacto.text,
                                        campoNotas.text
                                    )
                                } else {
                                    root.emitirEImprimirSolicitado(
                                        root.ventaSeleccionadaId,
                                        campoClienteNombre.text,
                                        campoClienteDoc.text,
                                        campoClienteContacto.text,
                                        campoNotas.text,
                                        root.imprimirAlEmitir
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }

        // ─────────────── 1: Listado de facturas ───────────────
        Flickable {
            id: scrollFacturas
            contentWidth: width
            contentHeight: facturasCol.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: facturasCol
                x: 18
                y: Theme.contentTopMargin
                width: Math.max(0, scrollFacturas.width - 36)
                spacing: Theme.colSpacing

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: qsTr("Facturas emitidas")
                            font.pixelSize: Theme.fs20
                            font.weight: Font.DemiBold
                            color: Theme.lab
                        }

                        Text {
                            text: qsTr("Completa datos adicionales posteriores a la venta, imprime con confirmación o anula sin borrar.")
                            font.pixelSize: Theme.fs13
                            color: Theme.lab2
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }

                    NexoButton {
                        variant: "neutral"
                        text: qsTr("Actualizar")
                        onClicked: facturacionController.recargar()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: listaFacturas.count > 0 ? facturasListCol.implicitHeight : 140
                    radius: Theme.radiusCard
                    color: Theme.card
                    clip: true

                    ColumnLayout {
                        id: facturasListCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        visible: listaFacturas.count > 0
                        spacing: 0

                        Repeater {
                            id: listaFacturas
                            model: facturasModel

                            delegate: Item {
                                required property string idOperacion
                                required property string idVentaOrigen
                                required property string clienteNombre
                                required property string clienteDocumento
                                required property string clienteContacto
                                required property string notas
                                required property string estilo
                                required property double total
                                required property string estado
                                required property string fecha
                                required property string hora
                                required property int index

                                readonly property bool anulada: estado === "Anulada"

                                Layout.fillWidth: true
                                implicitHeight: Math.max(66, factRowInner.implicitHeight + 18)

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
                                    id: factRowInner
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 12
                                    anchors.topMargin: 9
                                    anchors.bottomMargin: 9
                                    spacing: 10

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 3

                                        Flow {
                                            Layout.fillWidth: true
                                            spacing: 8

                                            Text {
                                                text: idOperacion + " · " + clienteNombre
                                                font.pixelSize: Theme.fs13
                                                font.weight: Font.Medium
                                                color: Theme.lab
                                            }

                                            StatusChip {
                                                text: anulada ? qsTr("Anulada") : qsTr("Emitida")
                                                tone: anulada ? "error" : "success"
                                            }
                                        }

                                        Text {
                                            text: (idVentaOrigen.length > 0 ? idVentaOrigen + " · " : "")
                                                  + (clienteDocumento.length > 0 ? clienteDocumento + " · " : "")
                                                  + root.nombreEstilo(estilo)
                                                  + " · " + fecha + " " + hora
                                            font.pixelSize: Theme.fs12
                                            font.features: ({ "tnum": 1 })
                                            color: Theme.lab2
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }

                                    Text {
                                        text: Theme.formatoCOP(total)
                                        font.pixelSize: Theme.fs13
                                        font.weight: Font.DemiBold
                                        font.features: ({ "tnum": 1 })
                                        color: Theme.lab
                                    }

                                    NexoButton {
                                        variant: "row"
                                        text: qsTr("Imprimir")
                                        onClicked: root.solicitarImpresion(idOperacion)
                                    }

                                    NexoButton {
                                        visible: !anulada
                                        variant: "rowAccent"
                                        text: qsTr("Completar")
                                        onClicked: root.cargarFacturaParaCompletar(
                                            idOperacion, idVentaOrigen, clienteNombre, clienteDocumento, clienteContacto, notas
                                        )
                                    }

                                    NexoButton {
                                        visible: !anulada
                                        variant: "row"
                                        text: qsTr("Anular")
                                        onClicked: {
                                            campoFacturaAnular.text = idOperacion
                                            root.cambiarSubmodulo(2)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: listaFacturas.count === 0
                        text: qsTr("Aún no se han emitido facturas.")
                        font.pixelSize: Theme.fs13
                        color: Theme.lab2
                    }
                }
            }
        }

        // ─────────────── 2: Anulación de factura (solo escritura, VA-1) ───────────────
        Flickable {
            id: scrollAnulacion
            contentWidth: width
            contentHeight: anulacionCard.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Rectangle {
                id: anulacionCard
                x: Math.round((scrollAnulacion.width - width) / 2)
                y: Theme.contentTopMargin
                width: Math.min(540, scrollAnulacion.width - 36)
                implicitHeight: anulacionCol.implicitHeight + 36
                radius: Theme.radiusCard
                color: Theme.card

                ColumnLayout {
                    id: anulacionCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 18
                    spacing: 12

                    Text {
                        text: qsTr("Anular factura")
                        font.pixelSize: Theme.fs20
                        font.weight: Font.DemiBold
                        color: Theme.lab
                    }

                    Text {
                        text: qsTr("Las facturas nunca se eliminan (VA-1). La anulación crea un registro autónomo ANULACION-N.")
                        font.pixelSize: Theme.fs13
                        color: Theme.lab2
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                        color: Theme.sep
                    }

                    Text { text: qsTr("ID de factura origen"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: campoFacturaAnular
                        Layout.fillWidth: true
                        placeholderText: qsTr("Ej. FACTURA-1")
                    }

                    Text { text: qsTr("Motivo de anulación"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: campoMotivoAnulacion
                        Layout.fillWidth: true
                        placeholderText: qsTr("Ej. Error en datos del cliente")
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        spacing: 10

                        NexoButton {
                            variant: "accent"
                            Layout.fillWidth: true
                            text: qsTr("Registrar anulación")
                            onClicked: facturacionController.anularFactura(
                                campoFacturaAnular.text,
                                campoMotivoAnulacion.text
                            )
                        }

                        NexoButton {
                            variant: "neutral"
                            text: qsTr("Limpiar")
                            onClicked: root.limpiarAnulacion()
                        }
                    }
                }
            }
        }

        // ─────────────── 3: Estilo de factura (actualmente un único estilo) ───────────────
        Flickable {
            id: scrollEstilo
            contentWidth: width
            contentHeight: estiloCol.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: estiloCol
                x: 18
                y: Theme.contentTopMargin
                width: Math.max(0, scrollEstilo.width - 36)
                spacing: Theme.colSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text: qsTr("Estilo de la factura")
                        font.pixelSize: Theme.fs20
                        font.weight: Font.DemiBold
                        color: Theme.lab
                    }

                    Text {
                        text: qsTr("Escoge el formato visual para tus facturas. Actualmente está disponible el estilo Ticket Universal (80 mm / estándar).")
                        font.pixelSize: Theme.fs13
                        color: Theme.lab2
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: estilosListCol.implicitHeight
                    radius: Theme.radiusCard
                    color: Theme.card
                    clip: true

                    ColumnLayout {
                        id: estilosListCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: 0

                        Repeater {
                            model: facturacionController.estilosDisponibles

                            delegate: Item {
                                required property var modelData
                                required property int index
                                readonly property bool activo: facturacionController.estiloSeleccionado === modelData.id

                                Layout.fillWidth: true
                                implicitHeight: Math.max(66, estiloRowInner.implicitHeight + 20)

                                Rectangle {
                                    visible: index > 0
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
                                    color: activo ? Theme.selectionBg : "transparent"
                                }

                                RowLayout {
                                    id: estiloRowInner
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 14
                                    anchors.topMargin: 10
                                    anchors.bottomMargin: 10
                                    spacing: 12

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Flow {
                                            Layout.fillWidth: true
                                            spacing: 8

                                            Text {
                                                text: modelData.nombre
                                                font.pixelSize: Theme.fs15
                                                font.weight: Font.DemiBold
                                                color: activo ? Theme.accent : Theme.lab
                                            }

                                            StatusChip {
                                                visible: activo
                                                text: qsTr("Seleccionado")
                                                tone: "accent"
                                            }
                                        }

                                        Text {
                                            text: modelData.descripcion
                                            font.pixelSize: Theme.fs12
                                            color: Theme.lab2
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }

                                    NexoButton {
                                        variant: activo ? "rowAccent" : "row"
                                        text: activo ? qsTr("Activo") : qsTr("Usar estilo")
                                        onClicked: facturacionController.estiloSeleccionado = modelData.id
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: previewCol.implicitHeight + 36
                    radius: Theme.radiusCard
                    color: Theme.card

                    ColumnLayout {
                        id: previewCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 18
                        spacing: 10

                        Text {
                            text: qsTr("Vista previa · ") + root.nombreEstilo(facturacionController.estiloSeleccionado)
                            font.pixelSize: Theme.fs13
                            font.weight: Font.Medium
                            color: Theme.lab2
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        Text {
                            text: configuracionController.nombreComercio.length > 0
                                  ? configuracionController.nombreComercio
                                  : qsTr("Comercio Nexo")
                            font.pixelSize: Theme.fs17
                            font.weight: Font.DemiBold
                            color: Theme.lab
                        }

                        Text {
                            text: (configuracionController.nitComercio.length > 0 ? "NIT: " + configuracionController.nitComercio + " · " : "")
                                  + (configuracionController.direccionComercio.length > 0 ? configuracionController.direccionComercio : qsTr("Dirección del establecimiento"))
                            font.pixelSize: Theme.fs12
                            color: Theme.lab2
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: qsTr("FACTURA-1 · Consumidor final"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab }
                            Item { Layout.fillWidth: true }
                            Text { text: qsTr("1 × Producto ejemplo"); font.pixelSize: Theme.fs12; color: Theme.lab2 }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: qsTr("Total"); font.pixelSize: Theme.fs13; font.weight: Font.Medium; color: Theme.lab2 }
                            Item { Layout.fillWidth: true }
                            Text { text: Theme.formatoCOP(15000); font.pixelSize: Theme.fs20; font.weight: Font.DemiBold; font.features: ({ "tnum": 1 }); color: Theme.lab }
                        }

                        Text {
                            visible: configuracionController.pieFactura.length > 0
                            text: configuracionController.pieFactura
                            font.pixelSize: Theme.fs12
                            color: Theme.lab2
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }
    }
}
