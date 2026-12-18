import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

Item {
    id: root

    // 0: Apariencia, 1: Comercio, 2: Sistema
    required property int submodulo

    component NexoSwitch: Item {
        id: sw
        property bool checked: false
        property string accessibleLabel: ""
        signal toggled(bool value)

        implicitWidth: 44
        implicitHeight: 26
        activeFocusOnTab: true
        Accessible.role: Accessible.CheckBox
        Accessible.name: accessibleLabel
        Accessible.checked: checked
        Keys.onSpacePressed: sw.toggled(!sw.checked)
        Keys.onReturnPressed: sw.toggled(!sw.checked)

        Rectangle {
            visible: sw.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: height / 2
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
        }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: sw.checked ? Theme.accent : Theme.fill
            Behavior on color {
                enabled: !Theme.reducirMovimiento
                ColorAnimation { duration: Theme.animFast }
            }

            Rectangle {
                width: 22
                height: 22
                radius: 11
                y: 2
                x: sw.checked ? parent.width - width - 2 : 2
                color: "#ffffff"
                Behavior on x {
                    enabled: !Theme.reducirMovimiento
                    NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                sw.forceActiveFocus()
                sw.toggled(!sw.checked)
            }
        }
    }

    StackLayout {
        anchors.fill: parent
        currentIndex: root.submodulo

        // ─────────────── 0: Apariencia e Identidad (dominio-4) ───────────────
        Flickable {
            id: scrollApariencia
            contentWidth: width
            contentHeight: aparienciaCol.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: aparienciaCol
                x: 18
                y: Theme.contentTopMargin
                width: Math.max(0, scrollApariencia.width - 36)
                spacing: Theme.colSpacing

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: qsTr("Configuración")
                            font.pixelSize: Theme.fs26
                            font.weight: Font.DemiBold
                            font.letterSpacing: -0.52
                            color: Theme.lab
                        }

                        Text {
                            text: qsTr("Personaliza la lectura, el material y el aspecto de Nexo como parte de tu espacio de trabajo.")
                            font.pixelSize: Theme.fs13
                            font.weight: Font.Normal
                            color: Theme.lab2
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }

                    NexoButton {
                        variant: "neutral"
                        text: qsTr("Restablecer")
                        onClicked: configuracionController.restablecerApariencia()
                    }
                }

                // Tarjeta 1: Tamaño de fuente
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: fuenteCol.implicitHeight + 28
                    radius: Theme.radiusCard
                    color: Theme.card

                    ColumnLayout {
                        id: fuenteCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Tamaño de fuente")
                                    font.pixelSize: Theme.fs15
                                    font.weight: Font.DemiBold
                                    color: Theme.lab
                                }

                                Text {
                                    text: qsTr("Escala global de texto (siempre respeta el mínimo legible de 11 px).")
                                    font.pixelSize: Theme.fs12
                                    color: Theme.lab2
                                }
                            }

                            StatusChip {
                                text: Theme.fuenteBasePx + " px (" + Math.round(Theme.escalaFuente * 100) + " %)"
                                tone: "accent"
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            NexoButton {
                                variant: "circle"
                                text: "−"
                                accessibleName: qsTr("Reducir tamaño de fuente")
                                enabled: Theme.escalaFuente > 0.855
                                onClicked: configuracionController.escalaFuente = Theme.escalaFuente - 0.05
                            }

                            Slider {
                                id: sliderFuente
                                Layout.fillWidth: true
                                from: 0.85
                                to: 1.65
                                stepSize: 0.05
                                value: Theme.escalaFuente
                                onMoved: configuracionController.escalaFuente = value

                                background: Rectangle {
                                    x: sliderFuente.leftPadding
                                    y: sliderFuente.topPadding + sliderFuente.availableHeight / 2 - height / 2
                                    width: sliderFuente.availableWidth
                                    height: 6
                                    radius: 3
                                    color: Theme.fill

                                    Rectangle {
                                        width: sliderFuente.visualPosition * parent.width
                                        height: parent.height
                                        radius: 3
                                        color: Theme.accent
                                    }
                                }

                                handle: Rectangle {
                                    x: sliderFuente.leftPadding + sliderFuente.visualPosition * (sliderFuente.availableWidth - width)
                                    y: sliderFuente.topPadding + sliderFuente.availableHeight / 2 - height / 2
                                    width: 20
                                    height: 20
                                    radius: 10
                                    color: Theme.card
                                    border.width: 2
                                    border.color: Theme.accent
                                }
                            }

                            NexoButton {
                                variant: "circle"
                                text: "+"
                                accessibleName: qsTr("Aumentar tamaño de fuente")
                                enabled: Theme.escalaFuente < 1.645
                                onClicked: configuracionController.escalaFuente = Theme.escalaFuente + 0.05
                            }
                        }

                        Flow {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: [
                                    { etiqueta: qsTr("Pequeña (12 px)"), escala: 0.92 },
                                    { etiqueta: qsTr("Normal (13 px)"), escala: 1.00 },
                                    { etiqueta: qsTr("Grande (15 px)"), escala: 1.15 },
                                    { etiqueta: qsTr("Accesible (18 px)"), escala: 1.39 },
                                    { etiqueta: qsTr("Extra (20 px)"), escala: 1.54 }
                                ]

                                delegate: NexoButton {
                                    required property var modelData
                                    variant: Math.abs(Theme.escalaFuente - modelData.escala) < 0.03 ? "rowAccent" : "row"
                                    text: modelData.etiqueta
                                    onClicked: configuracionController.escalaFuente = modelData.escala
                                }
                            }
                        }
                    }
                }

                // Tarjeta 2: Transparencia y movimiento
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: transpCol.implicitHeight + 28
                    radius: Theme.radiusCard
                    color: Theme.card

                    ColumnLayout {
                        id: transpCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Transparencia del vidrio")
                                    font.pixelSize: Theme.fs15
                                    font.weight: Font.DemiBold
                                    color: Theme.lab
                                }

                                Text {
                                    text: qsTr("Aumenta o reduce la transparencia en la barra lateral, barra superior y paneles flotantes.")
                                    font.pixelSize: Theme.fs12
                                    color: Theme.lab2
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            StatusChip {
                                text: Theme.reducirTransparencia
                                      ? qsTr("Opaco")
                                      : Math.round(Theme.nivelTransparencia * 100) + " %"
                                tone: Theme.reducirTransparencia ? "neutral" : "accent"
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            opacity: Theme.reducirTransparencia ? 0.45 : 1.0

                            NexoButton {
                                variant: "circle"
                                text: "−"
                                enabled: !Theme.reducirTransparencia && Theme.nivelTransparencia > 0.01
                                accessibleName: qsTr("Reducir transparencia")
                                onClicked: configuracionController.nivelTransparencia = Theme.nivelTransparencia - 0.10
                            }

                            Slider {
                                id: sliderTransparencia
                                Layout.fillWidth: true
                                enabled: !Theme.reducirTransparencia
                                from: 0.0
                                to: 1.0
                                stepSize: 0.04
                                value: Theme.nivelTransparencia
                                onMoved: configuracionController.nivelTransparencia = value

                                background: Rectangle {
                                    x: sliderTransparencia.leftPadding
                                    y: sliderTransparencia.topPadding + sliderTransparencia.availableHeight / 2 - height / 2
                                    width: sliderTransparencia.availableWidth
                                    height: 6
                                    radius: 3
                                    color: Theme.fill

                                    Rectangle {
                                        width: sliderTransparencia.visualPosition * parent.width
                                        height: parent.height
                                        radius: 3
                                        color: Theme.accent
                                    }
                                }

                                handle: Rectangle {
                                    x: sliderTransparencia.leftPadding + sliderTransparencia.visualPosition * (sliderTransparencia.availableWidth - width)
                                    y: sliderTransparencia.topPadding + sliderTransparencia.availableHeight / 2 - height / 2
                                    width: 20
                                    height: 20
                                    radius: 10
                                    color: Theme.card
                                    border.width: 2
                                    border.color: Theme.accent
                                }
                            }

                            NexoButton {
                                variant: "circle"
                                text: "+"
                                enabled: !Theme.reducirTransparencia && Theme.nivelTransparencia < 0.99
                                accessibleName: qsTr("Aumentar transparencia")
                                onClicked: configuracionController.nivelTransparencia = Theme.nivelTransparencia + 0.10
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        // Respaldo opaco: Reducir transparencia
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Reducir transparencia")
                                    font.pixelSize: Theme.fs13
                                    font.weight: Font.Medium
                                    color: Theme.lab
                                }

                                Text {
                                    text: qsTr("Desactiva el desenfoque y usa superficies sólidas de alto contraste.")
                                    font.pixelSize: Theme.fs12
                                    color: Theme.lab2
                                }
                            }

                            NexoSwitch {
                                checked: Theme.reducirTransparencia
                                accessibleLabel: qsTr("Reducir transparencia")
                                onToggled: function(val) { configuracionController.reducirTransparencia = val }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        // Reducir movimiento
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Reducir movimiento")
                                    font.pixelSize: Theme.fs13
                                    font.weight: Font.Medium
                                    color: Theme.lab
                                }

                                Text {
                                    text: qsTr("Elimina animaciones de resorte y transiciones visuales.")
                                    font.pixelSize: Theme.fs12
                                    color: Theme.lab2
                                }
                            }

                            NexoSwitch {
                                checked: Theme.reducirMovimiento
                                accessibleLabel: qsTr("Reducir movimiento")
                                onToggled: function(val) { configuracionController.reducirMovimiento = val }
                            }
                        }
                    }
                }

                // Tarjeta 3: Tema y color de acento
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: temaCol.implicitHeight + 28
                    radius: Theme.radiusCard
                    color: Theme.card

                    ColumnLayout {
                        id: temaCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Tema")
                                    font.pixelSize: Theme.fs15
                                    font.weight: Font.DemiBold
                                    color: Theme.lab
                                }

                                Text {
                                    text: qsTr("Sigue la preferencia del sistema o fija modo claro u oscuro.")
                                    font.pixelSize: Theme.fs12
                                    color: Theme.lab2
                                }
                            }

                            SegmentedControl {
                                model: [
                                    { id: 0, titulo: qsTr("Sistema") },
                                    { id: 1, titulo: qsTr("Claro") },
                                    { id: 2, titulo: qsTr("Oscuro") }
                                ]
                                currentIndex: Theme.preferenciaTema
                                onActivated: function(idx) { configuracionController.preferenciaTema = idx }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                            color: Theme.sep
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Color de acento")
                                    font.pixelSize: Theme.fs13
                                    font.weight: Font.Medium
                                    color: Theme.lab
                                }

                                Text {
                                    text: Theme.nombreAcentoActual()
                                    font.pixelSize: Theme.fs12
                                    color: Theme.lab2
                                }
                            }

                            Row {
                                spacing: 10

                                Repeater {
                                    model: Theme.presetsAcento

                                    delegate: Item {
                                        id: swatch
                                        required property var modelData
                                        readonly property bool activo: Theme.presetAcento === modelData.id

                                        width: 32
                                        height: 32
                                        activeFocusOnTab: true
                                        Accessible.role: Accessible.Button
                                        Accessible.name: qsTr("Acento ") + modelData.nombre
                                        Keys.onReturnPressed: configuracionController.presetAcento = modelData.id
                                        Keys.onSpacePressed: configuracionController.presetAcento = modelData.id

                                        Rectangle {
                                            visible: swatch.activo || swatch.activeFocus
                                            anchors.fill: parent
                                            radius: 16
                                            color: "transparent"
                                            border.width: 2
                                            border.color: swatch.modelData.color
                                        }

                                        Rectangle {
                                            width: 22
                                            height: 22
                                            radius: 11
                                            anchors.centerIn: parent
                                            color: swatch.modelData.color
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                swatch.forceActiveFocus()
                                                configuracionController.presetAcento = swatch.modelData.id
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ─────────────── 1: Datos del comercio ───────────────
        Flickable {
            id: scrollComercio
            contentWidth: width
            contentHeight: comercioCard.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Rectangle {
                id: comercioCard
                x: Math.round((scrollComercio.width - width) / 2)
                y: Theme.contentTopMargin
                width: Math.min(540, scrollComercio.width - 36)
                implicitHeight: comercioCol.implicitHeight + 36
                radius: Theme.radiusCard
                color: Theme.card

                ColumnLayout {
                    id: comercioCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 18
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: qsTr("Datos del comercio")
                            font.pixelSize: Theme.fs20
                            font.weight: Font.DemiBold
                            color: Theme.lab
                        }

                        Text {
                            text: qsTr("Identidad comercial del establecimiento para tickets y futuras extensiones.")
                            font.pixelSize: Theme.fs13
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

                    Text { text: qsTr("Razón social o nombre del comercio"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: comNombre
                        Layout.fillWidth: true
                        text: configuracionController.nombreComercio
                        placeholderText: qsTr("Ej. Mercado Nexo")
                    }

                    Text { text: qsTr("NIT o identificación"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: comNit
                        Layout.fillWidth: true
                        text: configuracionController.nitComercio
                        placeholderText: qsTr("Opcional")
                    }

                    Text { text: qsTr("Dirección"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: comDireccion
                        Layout.fillWidth: true
                        text: configuracionController.direccionComercio
                        placeholderText: qsTr("Dirección del establecimiento")
                    }

                    Text { text: qsTr("Teléfono"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: comTelefono
                        Layout.fillWidth: true
                        text: configuracionController.telefonoComercio
                        placeholderText: qsTr("Teléfono de contacto")
                    }

                    Text { text: qsTr("Nota al pie"); font.pixelSize: Theme.fs12; font.weight: Font.Medium; color: Theme.lab2 }
                    NexoInput {
                        id: comPie
                        Layout.fillWidth: true
                        text: configuracionController.pieFactura
                        placeholderText: qsTr("Ej. Gracias por su compra")
                    }

                    NexoButton {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        implicitHeight: 38
                        variant: "accent"
                        text: qsTr("Guardar datos del comercio")
                        onClicked: {
                            configuracionController.guardarComercio({
                                "nombre": comNombre.text,
                                "nit": comNit.text,
                                "direccion": comDireccion.text,
                                "telefono": comTelefono.text,
                                "pieFactura": comPie.text
                            })
                        }
                    }
                }
            }
        }

        // ─────────────── 2: Sistema (solo lectura, ADR-1) ───────────────
        Flickable {
            id: scrollSistema
            contentWidth: width
            contentHeight: sistemaCol.implicitHeight + Theme.contentTopMargin + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: sistemaCol
                x: 18
                y: Theme.contentTopMargin
                width: Math.max(0, scrollSistema.width - 36)
                spacing: Theme.colSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3

                    Text {
                        text: qsTr("Información del sistema")
                        font.pixelSize: Theme.fs20
                        font.weight: Font.DemiBold
                        color: Theme.lab
                    }

                    Text {
                        text: qsTr("Diagnóstico de solo lectura de la persistencia en archivo único (ADR-1).")
                        font.pixelSize: Theme.fs13
                        color: Theme.lab2
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: sysListCol.implicitHeight
                    radius: Theme.radiusCard
                    color: Theme.card

                    ColumnLayout {
                        id: sysListCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        spacing: 0

                        Repeater {
                            model: [
                                { titulo: qsTr("Archivo de base de datos"), valor: configuracionController.rutaBaseDatos },
                                { titulo: qsTr("Configuración SQLite (ADR-1)"), valor: configuracionController.modoSqlite },
                                { titulo: qsTr("Política de datos (VA-1)"), valor: qsTr("Solo escritura · Sin eliminación") },
                                { titulo: qsTr("Versión de Nexo"), valor: configuracionController.versionApp }
                            ]

                            delegate: Item {
                                required property var modelData
                                required property int index

                                Layout.fillWidth: true
                                implicitHeight: Math.max(56, sysRowInner.implicitHeight + 18)

                                Rectangle {
                                    visible: index > 0
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.leftMargin: 14
                                    anchors.right: parent.right
                                    height: 1 / Math.max(1, Screen.devicePixelRatio)
                                    color: Theme.sep
                                }

                                ColumnLayout {
                                    id: sysRowInner
                                    anchors.fill: parent
                                    anchors.leftMargin: 14
                                    anchors.rightMargin: 14
                                    anchors.topMargin: 9
                                    anchors.bottomMargin: 9
                                    spacing: 2

                                    Text {
                                        text: modelData.titulo
                                        font.pixelSize: Theme.fs12
                                        font.weight: Font.Medium
                                        color: Theme.lab2
                                    }

                                    Text {
                                        text: modelData.valor
                                        font.pixelSize: Theme.fs13
                                        font.weight: Font.Medium
                                        color: Theme.lab
                                        elide: Text.ElideMiddle
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
