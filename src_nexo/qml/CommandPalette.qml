import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    property Item backdrop: null
    property var acciones: []
    property bool abierta: false

    signal comandoEjecutado(string idComando)

    anchors.fill: parent
    visible: abierta
    z: 90

    property int indiceSeleccionado: 0
    property var accionesFiltradas: []

    function abrir() {
        abierta = true
        campoBusqueda.text = ""
        recalcularFiltro()
        campoBusqueda.forceActiveFocus()
    }

    function cerrar() {
        abierta = false
    }

    function recalcularFiltro() {
        const q = campoBusqueda.text.trim().toLowerCase()
        const lista = []
        for (let i = 0; i < acciones.length; i++) {
            const a = acciones[i]
            const haystack = (a.titulo + " " + (a.subtitulo || "") + " " + (a.atajo || "")).toLowerCase()
            if (q.length === 0 || haystack.indexOf(q) !== -1) {
                lista.push(a)
            }
        }
        accionesFiltradas = lista
        indiceSeleccionado = lista.length > 0 ? 0 : -1
    }

    function ejecutarActual() {
        if (indiceSeleccionado >= 0 && indiceSeleccionado < accionesFiltradas.length) {
            const cmd = accionesFiltradas[indiceSeleccionado]
            cerrar()
            comandoEjecutado(cmd.id)
        }
    }

    onAccionesChanged: if (abierta) recalcularFiltro()

    // Velo sutil clicable para cerrar
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, Theme.lightMode ? 0.16 : 0.36)

        MouseArea {
            anchors.fill: parent
            onClicked: root.cerrar()
        }
    }

    // Tarjeta de vidrio de radio 20, centrada al 14 % de altura (adaptable a fuente)
    Item {
        id: paletteBox
        readonly property int rowHeightEst: Math.max(44, Theme.fs13 + Theme.fs11 + 22)
        width: Math.min(Math.round(500 * Math.max(1.0, Theme.escalaFuente * 0.90)), root.width - 32)
        height: Math.min(Math.round(root.height * 0.76), Math.max(64, Theme.fs16 + 44) + Math.max(60, Math.min(accionesFiltradas.length, 8) * rowHeightEst) + 24)
        x: Math.round((root.width - width) / 2)
        y: Math.round(root.height * 0.14)

        GlassSurface {
            anchors.fill: parent
            backdrop: root.backdrop
            sourceX: paletteBox.x
            sourceY: paletteBox.y
            radius: Theme.radiusPalette
            live: root.abierta
            shadowEnabled: true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            // Campo de texto sin borde de 16 px
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                spacing: 8

                NexoIcon {
                    name: "comandos"
                    color: Theme.lab2
                }

                NexoInput {
                    id: campoBusqueda
                    Layout.fillWidth: true
                    borderless: true
                    leftPadding: 4
                    rightPadding: 4
                    placeholderText: qsTr("Buscar comando, vista o ajuste…")
                    onTextChanged: root.recalcularFiltro()

                    Keys.onEscapePressed: root.cerrar()
                    Keys.onDownPressed: {
                        if (root.accionesFiltradas.length > 0) {
                            root.indiceSeleccionado = (root.indiceSeleccionado + 1) % root.accionesFiltradas.length
                            listaComandos.positionViewAtIndex(root.indiceSeleccionado, ListView.Contain)
                        }
                    }
                    Keys.onUpPressed: {
                        if (root.accionesFiltradas.length > 0) {
                            root.indiceSeleccionado = (root.indiceSeleccionado - 1 + root.accionesFiltradas.length) % root.accionesFiltradas.length
                            listaComandos.positionViewAtIndex(root.indiceSeleccionado, ListView.Contain)
                        }
                    }
                    Keys.onReturnPressed: root.ejecutarActual()
                    Keys.onEnterPressed: root.ejecutarActual()
                }

                StatusChip {
                    text: "Esc"
                    tone: "neutral"
                }
            }

            // Grupo opaco anidado con las acciones (sección 6)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.radiusCard
                color: Theme.card
                clip: true

                ListView {
                    id: listaComandos
                    anchors.fill: parent
                    anchors.margins: 6
                    model: root.accionesFiltradas
                    spacing: 2
                    clip: true

                    delegate: Item {
                        id: cmdRow
                        required property var modelData
                        required property int index
                        readonly property bool seleccionada: root.indiceSeleccionado === index

                        width: ListView.view.width
                        height: Math.max(42, cmdRowInner.implicitHeight + 14)

                        Accessible.role: Accessible.MenuItem
                        Accessible.name: modelData.titulo

                        Rectangle {
                            anchors.fill: parent
                            radius: Theme.radiusNavRow
                            color: cmdRow.seleccionada
                                   ? Theme.selectionBg
                                   : (cmdMouse.containsMouse ? Theme.fill : "transparent")
                        }

                        RowLayout {
                            id: cmdRowInner
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    text: cmdRow.modelData.titulo
                                    font.pixelSize: Theme.fs13
                                    font.weight: Font.Medium
                                    color: cmdRow.seleccionada ? Theme.accent : Theme.lab
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    visible: (cmdRow.modelData.subtitulo || "").length > 0
                                    text: cmdRow.modelData.subtitulo || ""
                                    font.pixelSize: Theme.fs11
                                    font.weight: Font.Normal
                                    color: Theme.lab2
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            Text {
                                visible: (cmdRow.modelData.atajo || "").length > 0
                                text: cmdRow.modelData.atajo || ""
                                font.pixelSize: Theme.fs11
                                font.weight: Font.Medium
                                color: Theme.lab2
                            }
                        }

                        MouseArea {
                            id: cmdMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: root.indiceSeleccionado = cmdRow.index
                            onClicked: {
                                root.indiceSeleccionado = cmdRow.index
                                root.ejecutarActual()
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: root.accionesFiltradas.length === 0
                    text: qsTr("No hay comandos que coincidan.")
                    font.pixelSize: Theme.fs13
                    color: Theme.lab2
                }
            }
        }
    }
}
