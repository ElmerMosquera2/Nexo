import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    // 0: Instaladas, 1: Activas, 2: Explorar (REQ-5)
    required property int submodulo

    onSubmoduloChanged: {
        extensionesModel.filtroVista = submodulo
    }

    Flickable {
        id: scrollExt
        anchors.fill: parent
        contentWidth: width
        contentHeight: extCol.implicitHeight + Theme.contentTopMargin + 28
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: extCol
            x: 18
            y: Theme.contentTopMargin
            width: Math.max(0, scrollExt.width - 36)
            spacing: Theme.colSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text: qsTr("Extensiones")
                        font.pixelSize: Theme.fs26
                        font.weight: Font.DemiBold
                        font.letterSpacing: -0.52
                        color: Theme.lab
                    }

                    Text {
                        text: qsTr("Módulos y complementos extensibles sobre el núcleo de Nexo sin escritura directa a SQLite.")
                        font.pixelSize: Theme.fs13
                        font.weight: Font.Normal
                        color: Theme.lab2
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                StatusChip {
                    text: extensionesModel.activasCount + " / " + extensionesModel.instaladasCount + qsTr(" activas")
                    tone: "accent"
                }
            }

            NexoInput {
                Layout.fillWidth: true
                placeholderText: qsTr("Buscar extensión por nombre, ID o categoría…")
                onTextChanged: extensionesModel.terminoBusqueda = text
            }

            // Lista agrupada opaca de extensiones
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: listaExt.count > 0 ? extListCol.implicitHeight : 148
                radius: Theme.radiusCard
                color: Theme.card
                clip: true

                ColumnLayout {
                    id: extListCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    visible: listaExt.count > 0
                    spacing: 0

                    Repeater {
                        id: listaExt
                        model: extensionesModel

                        delegate: Item {
                            id: extRow
                            required property string extId
                            required property string nombre
                            required property string version
                            required property string descripcion
                            required property string categoria
                            required property string autor
                            required property bool instalada
                            required property bool activa
                            required property bool esIntegrada
                            required property bool disponible
                            required property bool obligatoria
                            required property int index

                            Layout.fillWidth: true
                            implicitHeight: Math.max(70, rowBody.implicitHeight + 20)

                            Rectangle {
                                visible: extRow.index > 0
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                anchors.right: parent.right
                                height: 1 / Math.max(1, Screen.devicePixelRatio)
                                color: Theme.sep
                            }

                            RowLayout {
                                id: rowBody
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 12
                                anchors.topMargin: 10
                                anchors.bottomMargin: 10
                                spacing: 12

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3

                                    Flow {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Text {
                                            text: extRow.nombre
                                            font.pixelSize: Theme.fs13
                                            font.weight: Font.Medium
                                            color: Theme.lab
                                        }

                                        StatusChip {
                                            text: extRow.categoria
                                            tone: "neutral"
                                        }

                                        StatusChip {
                                            text: extRow.obligatoria
                                                  ? qsTr("Obligatoria")
                                                  : (!extRow.disponible
                                                     ? qsTr("Próximamente")
                                                     : (extRow.activa ? qsTr("Activa") : qsTr("Desactivada")))
                                            tone: extRow.obligatoria
                                                  ? "accent"
                                                  : (!extRow.disponible
                                                     ? "warning"
                                                     : (extRow.activa ? "success" : "neutral"))
                                        }
                                    }

                                    Text {
                                        text: extRow.descripcion
                                        font.pixelSize: Theme.fs12
                                        font.weight: Font.Normal
                                        color: Theme.lab2
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: extRow.extId + " · v" + extRow.version + " · " + extRow.autor
                                        font.pixelSize: Theme.fs11
                                        font.weight: Font.Normal
                                        color: Theme.lab2
                                    }
                                }

                                NexoButton {
                                    visible: extRow.instalada && extRow.disponible && !extRow.obligatoria
                                    variant: extRow.activa ? "row" : "rowAccent"
                                    text: extRow.activa ? qsTr("Desactivar") : qsTr("Activar")
                                    onClicked: extensionesModel.alternarActiva(extRow.extId)
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: listaExt.count === 0
                    text: qsTr("No se encontraron extensiones para este filtro.")
                    font.pixelSize: Theme.fs13
                    color: Theme.lab2
                }
            }
        }
    }
}
