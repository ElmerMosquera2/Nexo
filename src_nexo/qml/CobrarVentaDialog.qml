import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    property Item backdrop: null
    property bool abierta: false
    property double totalVenta: 0
    property int cantidadItems: 0

    signal cobroConfirmado(double montoRecibido, double devuelta, bool imprimirFactura)

    anchors.fill: parent
    visible: abierta
    z: 95

    property bool imprimirFactura: true

    readonly property double montoRecibido: {
        const limpio = campoRecibido.text.replace(/[^0-9.,]/g, "").replace(",", ".")
        const parsed = parseFloat(limpio)
        return isNaN(parsed) ? 0 : parsed
    }
    readonly property bool cubreTotal: totalVenta > 0 && montoRecibido >= totalVenta
    readonly property double devuelta: Math.max(0, montoRecibido - totalVenta)
    readonly property double faltante: Math.max(0, totalVenta - montoRecibido)

    function abrir(total, itemsCount) {
        totalVenta = total
        cantidadItems = itemsCount
        imprimirFactura = true // Marcado por defecto según Framer-1
        campoRecibido.text = Math.round(total).toString()
        abierta = true
        campoRecibido.forceActiveFocus()
        campoRecibido.selectAll()
    }

    function cerrar() {
        abierta = false
    }

    function confirmar() {
        if (!cubreTotal) return
        const rec = montoRecibido
        const dev = devuelta
        const imp = imprimirFactura
        cerrar()
        cobroConfirmado(rec, dev, imp)
    }

    // Velo sutil clicable para cerrar
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, Theme.lightMode ? 0.18 : 0.42)

        MouseArea {
            anchors.fill: parent
            onClicked: root.cerrar()
        }
    }

    // Panel de cobro en Liquid Glass con contenido opaco anidado
    Item {
        id: dialogBox
        width: Math.min(Math.round(440 * Math.max(1.0, Theme.escalaFuente * 0.90)), root.width - 32)
        height: dialogContent.implicitHeight + 24
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)

        GlassSurface {
            anchors.fill: parent
            backdrop: root.backdrop
            sourceX: dialogBox.x
            sourceY: dialogBox.y
            radius: Theme.radiusPalette
            live: root.abierta
            shadowEnabled: true
        }

        ColumnLayout {
            id: dialogContent
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 10

            // Encabezado del panel
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                spacing: 8

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: qsTr("Cobrar")
                        font.pixelSize: Theme.fs17
                        font.weight: Font.DemiBold
                        color: Theme.lab
                    }

                    Text {
                        text: root.cantidadItems + (root.cantidadItems === 1 ? qsTr(" producto en el ticket") : qsTr(" productos en el ticket"))
                        font.pixelSize: Theme.fs12
                        font.weight: Font.Normal
                        color: Theme.lab2
                    }
                }

                Text {
                    text: Theme.formatoCOP(root.totalVenta)
                    font.pixelSize: Theme.fs22
                    font.weight: Font.DemiBold
                    font.features: ({ "tnum": 1 })
                    color: Theme.lab
                }
            }

            // Cuerpo opaco anidado (capa de contenido)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: bodyCol.implicitHeight + 28
                radius: Theme.radiusCard
                color: Theme.card

                ColumnLayout {
                    id: bodyCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 14
                    spacing: 12

                    // Monto recibido
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("¿Cuánto se recibió?")
                            font.pixelSize: Theme.fs13
                            font.weight: Font.Medium
                            color: Theme.lab
                        }

                        NexoButton {
                            variant: "row"
                            text: qsTr("Monto exacto")
                            onClicked: {
                                campoRecibido.text = Math.round(root.totalVenta).toString()
                                campoRecibido.forceActiveFocus()
                            }
                        }
                    }

                    NexoInput {
                        id: campoRecibido
                        Layout.fillWidth: true
                        implicitHeight: 40
                        placeholderText: qsTr("Ej. 20000")
                        inputMethodHints: Qt.ImhFormattedNumbersOnly
                        Keys.onEscapePressed: root.cerrar()
                        Keys.onReturnPressed: root.confirmar()
                        Keys.onEnterPressed: root.confirmar()
                    }

                    // Devuelta / faltante en tiempo real
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Math.max(54, devueltaRow.implicitHeight + 20)
                        radius: Theme.radiusNavRow
                        color: root.cubreTotal ? Theme.successBg : Theme.errorBg

                        RowLayout {
                            id: devueltaRow
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8

                            Text {
                                Layout.fillWidth: true
                                text: root.cubreTotal ? qsTr("Devuelta") : qsTr("Falta por recibir")
                                font.pixelSize: Theme.fs13
                                font.weight: Font.Medium
                                color: root.cubreTotal ? Theme.successText : Theme.errorText
                            }

                            Text {
                                text: root.cubreTotal
                                      ? Theme.formatoCOP(root.devuelta)
                                      : Theme.formatoCOP(root.faltante)
                                font.pixelSize: Theme.fs20
                                font.weight: Font.DemiBold
                                font.features: ({ "tnum": 1 })
                                color: root.cubreTotal ? Theme.successText : Theme.errorText
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                        color: Theme.sep
                    }

                    // Campo de imprimir factura (marcado por defecto, con opción de omitir)
                    Item {
                        id: checkRow
                        Layout.fillWidth: true
                        implicitHeight: Math.max(44, checkInner.implicitHeight + 8)
                        activeFocusOnTab: true
                        Accessible.role: Accessible.CheckBox
                        Accessible.name: qsTr("Imprimir factura")
                        Accessible.checked: root.imprimirFactura
                        Keys.onSpacePressed: root.imprimirFactura = !root.imprimirFactura
                        Keys.onReturnPressed: root.imprimirFactura = !root.imprimirFactura

                        Rectangle {
                            visible: checkRow.activeFocus
                            anchors.fill: parent
                            anchors.margins: -3
                            radius: Theme.radiusNavRow + 2
                            color: "transparent"
                            border.width: 2
                            border.color: Theme.accent
                        }

                        RowLayout {
                            id: checkInner
                            anchors.fill: parent
                            anchors.leftMargin: 4
                            anchors.rightMargin: 4
                            spacing: 10

                            Rectangle {
                                Layout.preferredWidth: 20
                                Layout.preferredHeight: 20
                                radius: 6
                                color: root.imprimirFactura ? Theme.accent : "transparent"
                                border.width: root.imprimirFactura ? 0 : 1.5
                                border.color: Theme.lab2

                                NexoIcon {
                                    anchors.centerIn: parent
                                    visible: root.imprimirFactura
                                    width: 14
                                    height: 14
                                    name: "check"
                                    color: Theme.accentText
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    text: qsTr("Imprimir factura")
                                    font.pixelSize: Theme.fs13
                                    font.weight: Font.Medium
                                    color: Theme.lab
                                }

                                Text {
                                    text: root.imprimirFactura
                                          ? qsTr("Marcado por defecto. Desmarca para omitir la impresión.")
                                          : qsTr("Se omitirá la impresión de la factura al cobrar.")
                                    font.pixelSize: Theme.fs11
                                    font.weight: Font.Normal
                                    color: Theme.lab2
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                checkRow.forceActiveFocus()
                                root.imprimirFactura = !root.imprimirFactura
                            }
                        }
                    }
                }
            }

            // Botones de acción
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                NexoButton {
                    variant: "neutral"
                    Layout.fillWidth: true
                    implicitHeight: 38
                    text: qsTr("Cancelar")
                    onClicked: root.cerrar()
                }

                NexoButton {
                    variant: "accent"
                    Layout.fillWidth: true
                    implicitHeight: 38
                    enabled: root.cubreTotal
                    text: qsTr("Cobrar")
                    onClicked: root.confirmar()
                }
            }
        }
    }
}
