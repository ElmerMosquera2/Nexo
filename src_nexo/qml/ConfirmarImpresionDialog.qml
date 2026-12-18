import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    property Item backdrop: null
    property bool abierta: false
    property var resumen: ({})

    signal impresionConfirmada(string idOperacion)

    anchors.fill: parent
    visible: abierta
    z: 96

    function abrir(idOperacion) {
        resumen = impresionController.resumenParaImpresion(idOperacion)
        abierta = true
        btnConfirmarImprimir.forceActiveFocus()
    }

    function cerrar() {
        abierta = false
    }

    function confirmar() {
        const idOp = resumen.idOperacion || ""
        cerrar()
        if (idOp.length > 0) {
            impresionConfirmada(idOp)
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, Theme.lightMode ? 0.18 : 0.42)

        MouseArea {
            anchors.fill: parent
            onClicked: root.cerrar()
        }
    }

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

            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                spacing: 2

                Text {
                    text: qsTr("Confirmar impresión")
                    font.pixelSize: Theme.fs17
                    font.weight: Font.DemiBold
                    color: Theme.lab
                }

                Text {
                    text: qsTr("Verifica los datos del comprobante antes de enviarlo a impresión.")
                    font.pixelSize: Theme.fs12
                    color: Theme.lab2
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }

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
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            Layout.fillWidth: true
                            text: root.resumen.idOperacion || ""
                            font.pixelSize: Theme.fs15
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                            color: Theme.lab
                        }

                        StatusChip {
                            text: root.resumen.tipo || ""
                            tone: "accent"
                        }
                    }

                    Text {
                        text: (root.resumen.fecha || "") + " · " + (root.resumen.hora || "")
                              + ((root.resumen.cantidadItems || 0) > 0
                                 ? " · " + root.resumen.cantidadItems + qsTr(" productos")
                                 : "")
                        font.pixelSize: Theme.fs12
                        font.features: ({ "tnum": 1 })
                        color: Theme.lab2
                    }

                    Text {
                        visible: (root.resumen.clienteNombre || "").length > 0
                        text: qsTr("Cliente: ") + (root.resumen.clienteNombre || "")
                        font.pixelSize: Theme.fs13
                        color: Theme.lab
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    RowLayout {
                        visible: (root.resumen.total || 0) > 0
                        Layout.fillWidth: true

                        Text {
                            text: qsTr("Total")
                            font.pixelSize: Theme.fs13
                            color: Theme.lab2
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: Theme.formatoCOP(root.resumen.total || 0)
                            font.pixelSize: Theme.fs20
                            font.weight: Font.DemiBold
                            font.features: ({ "tnum": 1 })
                            color: Theme.lab
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                        color: Theme.sep
                    }

                    Text {
                        text: qsTr("Destino: ") + (root.resumen.impresora || impresionController.impresoraPredeterminada)
                        font.pixelSize: Theme.fs12
                        color: Theme.lab2
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                NexoButton {
                    variant: "neutral"
                    Layout.fillWidth: true
                    text: qsTr("Cancelar")
                    onClicked: root.cerrar()
                }

                NexoButton {
                    id: btnConfirmarImprimir
                    variant: "accent"
                    Layout.fillWidth: true
                    enabled: !!root.resumen.encontrado
                    text: qsTr("Imprimir")
                    Keys.onEscapePressed: root.cerrar()
                    onClicked: root.confirmar()
                }
            }
        }
    }
}
