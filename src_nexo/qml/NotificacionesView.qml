import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    // 0 = Todas, 1 = Errores (controlado por el segmentado de la barra superior)
    required property int submodulo

    onSubmoduloChanged: {
        notificacionesModel.soloErrores = (submodulo === 1)
    }

    Flickable {
        id: scrollArea
        anchors.fill: parent
        contentWidth: width
        contentHeight: contenidoCol.implicitHeight + Theme.contentTopMargin + 28
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: contenidoCol
            x: 18
            y: Theme.contentTopMargin
            width: Math.max(0, scrollArea.width - 36)
            spacing: Theme.colSpacing

            // Encabezado de página
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text: qsTr("Notificaciones")
                        font.pixelSize: Theme.fs26
                        font.weight: Font.DemiBold
                        font.letterSpacing: -0.52
                        color: Theme.lab
                    }

                    Text {
                        text: qsTr("Confirmaciones y errores de la sesión en memoria. No altera el registro en SQLite.")
                        font.pixelSize: Theme.fs13
                        font.weight: Font.Normal
                        color: Theme.lab2
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                StatusChip {
                    visible: notificacionesModel.erroresCount > 0
                    text: notificacionesModel.erroresCount + (notificacionesModel.erroresCount === 1 ? qsTr(" error") : qsTr(" errores"))
                    tone: "error"
                }

                NexoButton {
                    variant: "neutral"
                    enabled: notificacionesModel.totalCount > 0
                    text: qsTr("Limpiar sesión")
                    onClicked: notificacionesModel.limpiar()
                }
            }

            // Lista agrupada opaca (sección 6: REQ-3)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: listaNotif.count > 0 ? listaCol.implicitHeight : 148
                radius: Theme.radiusCard
                color: Theme.card
                clip: true

                ColumnLayout {
                    id: listaCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    visible: listaNotif.count > 0
                    spacing: 0

                    Repeater {
                        id: listaNotif
                        model: notificacionesModel

                        delegate: Item {
                            id: notifRow
                            required property string nivel
                            required property string modulo
                            required property string mensaje
                            required property string hora
                            required property bool leida
                            required property int index

                            readonly property bool esError: nivel === "Error"

                            Layout.fillWidth: true
                            implicitHeight: Math.max(54, rowInner.implicitHeight + 18)

                            // Separador de 0,5 px con sangría de 14 px (sección 6)
                            Rectangle {
                                visible: notifRow.index > 0
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                anchors.right: parent.right
                                height: 1 / Math.max(1, Screen.devicePixelRatio)
                                color: Theme.sep
                            }

                            RowLayout {
                                id: rowInner
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 12
                                anchors.topMargin: 9
                                anchors.bottomMargin: 9
                                spacing: 12

                                // Punto discreto para eventos recién llegados
                                Rectangle {
                                    Layout.preferredWidth: 7
                                    Layout.preferredHeight: 7
                                    radius: 3.5
                                    color: notifRow.esError ? Theme.errorText : Theme.accent
                                    opacity: notifRow.leida ? 0.0 : 1.0
                                }

                                StatusChip {
                                    text: notifRow.esError ? qsTr("Error") : qsTr("Confirmado")
                                    tone: notifRow.esError ? "error" : "success"
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        text: notifRow.mensaje
                                        font.pixelSize: Theme.fs13
                                        font.weight: Font.Medium
                                        color: Theme.lab
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: notifRow.modulo
                                        font.pixelSize: Theme.fs12
                                        font.weight: Font.Normal
                                        color: Theme.lab2
                                        Layout.fillWidth: true
                                    }
                                }

                                Text {
                                    text: notifRow.hora
                                    font.pixelSize: Theme.fs12
                                    font.weight: Font.Normal
                                    font.features: ({ "tnum": 1 })
                                    color: Theme.lab2
                                }
                            }
                        }
                    }
                }

                // Estado vacío
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: listaNotif.count === 0
                    spacing: 6

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.submodulo === 1
                              ? qsTr("No hay errores registrados en esta sesión.")
                              : qsTr("Aún no hay notificaciones en esta sesión.")
                        font.pixelSize: Theme.fs13
                        font.weight: Font.Medium
                        color: Theme.lab2
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("Las operaciones de Ventas e Inventario aparecerán aquí sin interrumpir tu trabajo.")
                        font.pixelSize: Theme.fs12
                        font.weight: Font.Normal
                        color: Theme.lab2
                    }
                }
            }
        }
    }
}
