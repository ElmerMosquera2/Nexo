import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

ApplicationWindow {
    id: window
    width: 1140
    height: 720
    minimumWidth: 780
    minimumHeight: 540
    visible: true
    title: qsTr("Nexo — Ventas e Inventario")
    color: Theme.bg

    // ─────────────────────────── Sincronización de identidad (dominio-4) ───────────────────────────
    function sincronizarTema() {
        Theme.preferenciaTema = configuracionController.preferenciaTema
        Theme.presetAcento = configuracionController.presetAcento
        Theme.escalaFuente = configuracionController.escalaFuente
        Theme.nivelTransparencia = configuracionController.nivelTransparencia
        Theme.reducirTransparencia = configuracionController.reducirTransparencia
        Theme.reducirMovimiento = configuracionController.reducirMovimiento
    }

    Component.onCompleted: sincronizarTema()

    Connections {
        target: configuracionController
        function onAparienciaChanged() {
            window.sincronizarTema()
        }
    }

    // ─────────────────────────── Navegación ───────────────────────────
    // 0 = Ventas (Home), 1 = Inventario, 2 = Notificaciones, 3 = Extensiones, 4 = Configuración
    property int moduloActual: 0
    property int submoduloVentas: 0          // 0: Venta, 1: Devolución, 2: Consulta, 3: Historial
    property int submoduloInventario: 0      // 0: Catálogo, 1: Ingreso, 2: Actualización
    property int submoduloNotificaciones: 0  // 0: Todas, 1: Errores
    property int submoduloExtensiones: 0     // 0: Instaladas, 1: Activas, 2: Explorar
    property int submoduloConfiguracion: 0   // 0: Apariencia, 1: Comercio, 2: Sistema

    // Barra lateral (208–220 px, colapsable con Ctrl+B)
    property bool sidebarForzadoCompacto: false
    readonly property bool sidebarCompacto: sidebarForzadoCompacto || width < 920
    readonly property int anchoSidebar: sidebarCompacto ? 68 : 216

    readonly property var modulosPrincipales: [
        { id: 0, titulo: qsTr("Ventas"), subtitulo: qsTr("Operaciones y cobro"), icono: "ventas" },
        { id: 1, titulo: qsTr("Inventario"), subtitulo: qsTr("Catálogo y escritura"), icono: "inventario" }
    ]

    readonly property var submenusVentas: [
        { id: 0, titulo: qsTr("Venta") },
        { id: 1, titulo: qsTr("Devolución") },
        { id: 2, titulo: qsTr("Consulta") },
        { id: 3, titulo: qsTr("Historial") }
    ]

    readonly property var submenusInventario: [
        { id: 0, titulo: qsTr("Catálogo") },
        { id: 1, titulo: qsTr("Ingreso") },
        { id: 2, titulo: qsTr("Actualización") }
    ]

    readonly property var submenusNotificaciones: [
        { id: 0, titulo: qsTr("Todas") },
        { id: 1, titulo: qsTr("Errores") }
    ]

    readonly property var submenusExtensiones: [
        { id: 0, titulo: qsTr("Instaladas") },
        { id: 1, titulo: qsTr("Activas") },
        { id: 2, titulo: qsTr("Explorar") }
    ]

    readonly property var submenusConfiguracion: [
        { id: 0, titulo: qsTr("Apariencia") },
        { id: 1, titulo: qsTr("Comercio") },
        { id: 2, titulo: qsTr("Sistema") }
    ]

    readonly property var submenusActuales: {
        if (moduloActual === 0) return submenusVentas
        if (moduloActual === 1) return submenusInventario
        if (moduloActual === 2) return submenusNotificaciones
        if (moduloActual === 3) return submenusExtensiones
        return submenusConfiguracion
    }

    readonly property int submoduloActivo: {
        if (moduloActual === 0) return submoduloVentas
        if (moduloActual === 1) return submoduloInventario
        if (moduloActual === 2) return submoduloNotificaciones
        if (moduloActual === 3) return submoduloExtensiones
        return submoduloConfiguracion
    }

    readonly property string tituloModuloActual: {
        if (moduloActual === 0) return qsTr("Ventas")
        if (moduloActual === 1) return qsTr("Inventario")
        if (moduloActual === 2) return qsTr("Notificaciones")
        if (moduloActual === 3) return qsTr("Extensiones")
        return qsTr("Configuración")
    }

    function seleccionarModulo(indice) {
        moduloActual = indice
        if (indice === 0) {
            ventasController.buscar("")
            ventasController.recargarHistorial()
        } else if (indice === 1) {
            inventarioController.recargar()
        } else if (indice === 2) {
            notificacionesModel.marcarTodasLeidas()
        }
    }

    function seleccionarSubmodulo(indice) {
        if (indice < 0 || indice >= submenusActuales.length) return
        if (moduloActual === 0) {
            submoduloVentas = indice
            if (indice === 3) {
                ventasController.recargarHistorial()
            } else {
                ventasController.buscar("")
            }
        } else if (moduloActual === 1) {
            submoduloInventario = indice
            inventarioController.recargar()
        } else if (moduloActual === 2) {
            submoduloNotificaciones = indice
        } else if (moduloActual === 3) {
            submoduloExtensiones = indice
        } else {
            submoduloConfiguracion = indice
        }
    }

    function construirComandos() {
        return [
            { id: "nav:ventas:0", titulo: qsTr("Ir a Ventas › Venta"), subtitulo: qsTr("Nueva venta y ticket"), atajo: "Ctrl+1" },
            { id: "nav:ventas:1", titulo: qsTr("Ir a Ventas › Devolución"), subtitulo: qsTr("Registrar devolución"), atajo: "Alt+2" },
            { id: "nav:ventas:2", titulo: qsTr("Ir a Ventas › Consulta"), subtitulo: qsTr("Buscar y registrar consulta"), atajo: "Alt+3" },
            { id: "nav:ventas:3", titulo: qsTr("Ir a Ventas › Historial"), subtitulo: qsTr("Registro general de operaciones"), atajo: "Alt+4" },
            { id: "nav:inv:0", titulo: qsTr("Ir a Inventario › Catálogo"), subtitulo: qsTr("Productos registrados"), atajo: "Ctrl+2" },
            { id: "nav:inv:1", titulo: qsTr("Ir a Inventario › Ingreso"), subtitulo: qsTr("Agregar nuevo producto"), atajo: "" },
            { id: "nav:inv:2", titulo: qsTr("Ir a Inventario › Actualización"), subtitulo: qsTr("Modificar producto existente"), atajo: "" },
            { id: "nav:notif", titulo: qsTr("Ir a Notificaciones"), subtitulo: qsTr("Confirmaciones y errores de sesión"), atajo: "Ctrl+3" },
            { id: "nav:ext", titulo: qsTr("Ir a Extensiones"), subtitulo: qsTr("Módulos y complementos extensibles"), atajo: "Ctrl+4" },
            { id: "nav:config", titulo: qsTr("Ir a Configuración"), subtitulo: qsTr("Fuente, transparencia, tema y comercio"), atajo: "Ctrl+," },
            { id: "pref:tema", titulo: Theme.lightMode ? qsTr("Cambiar a modo oscuro") : qsTr("Cambiar a modo claro"), subtitulo: qsTr("Apariencia de la ventana"), atajo: "" },
            { id: "pref:fuente+", titulo: qsTr("Aumentar tamaño de fuente"), subtitulo: qsTr("Escala actual: ") + Math.round(Theme.escalaFuente * 100) + " %", atajo: "" },
            { id: "pref:fuente-", titulo: qsTr("Reducir tamaño de fuente"), subtitulo: qsTr("Escala actual: ") + Math.round(Theme.escalaFuente * 100) + " %", atajo: "" },
            { id: "pref:transp+", titulo: qsTr("Aumentar transparencia"), subtitulo: qsTr("Nivel actual: ") + Math.round(Theme.nivelTransparencia * 100) + " %", atajo: "" },
            { id: "pref:transp-", titulo: qsTr("Reducir transparencia gradual"), subtitulo: qsTr("Nivel actual: ") + Math.round(Theme.nivelTransparencia * 100) + " %", atajo: "" },
            { id: "pref:transparencia", titulo: Theme.reducirTransparencia ? qsTr("Restaurar vidrio translúcido") : qsTr("Activar Reducir transparencia (opaco)"), subtitulo: qsTr("Respaldo opaco de accesibilidad"), atajo: "" },
            { id: "pref:movimiento", titulo: Theme.reducirMovimiento ? qsTr("Restaurar animaciones") : qsTr("Activar Reducir movimiento"), subtitulo: qsTr("Desactiva transiciones y resortes"), atajo: "" },
            { id: "pref:sidebar", titulo: window.sidebarForzadoCompacto ? qsTr("Expandir barra lateral") : qsTr("Contraer barra lateral"), subtitulo: qsTr("Espacio de trabajo"), atajo: "Ctrl+B" },
            { id: "accent:0", titulo: qsTr("Acento: Azul"), subtitulo: qsTr("Color base por defecto (#007aff)"), atajo: "" },
            { id: "accent:1", titulo: qsTr("Acento: Verde"), subtitulo: qsTr("Color base (#30a46c)"), atajo: "" },
            { id: "accent:2", titulo: qsTr("Acento: Naranja"), subtitulo: qsTr("Color base (#ff9500)"), atajo: "" },
            { id: "accent:3", titulo: qsTr("Acento: Rosa"), subtitulo: qsTr("Color base (#ff2d55)"), atajo: "" },
            { id: "accent:4", titulo: qsTr("Acento: Violeta"), subtitulo: qsTr("Color base (#af52de)"), atajo: "" }
        ]
    }

    function ejecutarComando(idComando) {
        if (idComando.startsWith("nav:ventas:")) {
            seleccionarModulo(0)
            seleccionarSubmodulo(parseInt(idComando.split(":")[2]))
        } else if (idComando.startsWith("nav:inv:")) {
            seleccionarModulo(1)
            seleccionarSubmodulo(parseInt(idComando.split(":")[2]))
        } else if (idComando === "nav:notif") {
            seleccionarModulo(2)
        } else if (idComando === "nav:ext") {
            seleccionarModulo(3)
        } else if (idComando === "nav:config") {
            seleccionarModulo(4)
        } else if (idComando === "pref:tema") {
            configuracionController.preferenciaTema = Theme.lightMode ? 2 : 1
            toast.mostrar(Theme.lightMode ? qsTr("Modo claro") : qsTr("Modo oscuro"))
        } else if (idComando === "pref:fuente+") {
            configuracionController.escalaFuente = Theme.escalaFuente + 0.05
            toast.mostrar(qsTr("Fuente: ") + Math.round(Theme.escalaFuente * 100) + " %")
        } else if (idComando === "pref:fuente-") {
            configuracionController.escalaFuente = Theme.escalaFuente - 0.05
            toast.mostrar(qsTr("Fuente: ") + Math.round(Theme.escalaFuente * 100) + " %")
        } else if (idComando === "pref:transp+") {
            configuracionController.reducirTransparencia = false
            configuracionController.nivelTransparencia = Theme.nivelTransparencia + 0.10
            toast.mostrar(qsTr("Transparencia: ") + Math.round(Theme.nivelTransparencia * 100) + " %")
        } else if (idComando === "pref:transp-") {
            configuracionController.nivelTransparencia = Theme.nivelTransparencia - 0.10
            toast.mostrar(qsTr("Transparencia: ") + Math.round(Theme.nivelTransparencia * 100) + " %")
        } else if (idComando === "pref:transparencia") {
            configuracionController.reducirTransparencia = !Theme.reducirTransparencia
            toast.mostrar(Theme.reducirTransparencia
                          ? qsTr("Reducir transparencia activado")
                          : qsTr("Vidrio translúcido restaurado"))
        } else if (idComando === "pref:movimiento") {
            configuracionController.reducirMovimiento = !Theme.reducirMovimiento
            toast.mostrar(Theme.reducirMovimiento
                          ? qsTr("Reducir movimiento activado")
                          : qsTr("Animaciones restauradas"))
        } else if (idComando === "pref:sidebar") {
            sidebarForzadoCompacto = !sidebarForzadoCompacto
        } else if (idComando.startsWith("accent:")) {
            const idx = parseInt(idComando.split(":")[1])
            configuracionController.presetAcento = idx
            toast.mostrar(qsTr("Acento: ") + Theme.nombreAcentoActual())
        }
    }

    // Si ya estamos en Notificaciones y llega un nuevo evento, lo marcamos leído al instante
    Connections {
        target: notificacionesModel
        function onNotificacionRecibida() {
            if (window.moduloActual === 2) {
                notificacionesModel.marcarTodasLeidas()
            }
        }
    }

    // ─────────────────────────── Atajos (sección 9) ───────────────────────────
    Shortcut { sequence: "Ctrl+1"; onActivated: window.seleccionarModulo(0) }
    Shortcut { sequence: "Ctrl+2"; onActivated: window.seleccionarModulo(1) }
    Shortcut { sequence: "Ctrl+3"; onActivated: window.seleccionarModulo(2) }
    Shortcut { sequence: "Ctrl+4"; onActivated: window.seleccionarModulo(3) }
    Shortcut { sequence: "Ctrl+,"; onActivated: window.seleccionarModulo(4) }
    Shortcut { sequence: "Ctrl+B"; onActivated: window.sidebarForzadoCompacto = !window.sidebarForzadoCompacto }
    Shortcut {
        sequence: "Ctrl+K"
        onActivated: {
            if (commandPalette.abierta) {
                commandPalette.cerrar()
            } else {
                commandPalette.acciones = window.construirComandos()
                commandPalette.abrir()
            }
        }
    }

    Shortcut { sequence: "Alt+1"; enabled: window.submenusActuales.length > 0; onActivated: window.seleccionarSubmodulo(0) }
    Shortcut { sequence: "Alt+2"; enabled: window.submenusActuales.length > 1; onActivated: window.seleccionarSubmodulo(1) }
    Shortcut { sequence: "Alt+3"; enabled: window.submenusActuales.length > 2; onActivated: window.seleccionarSubmodulo(2) }
    Shortcut { sequence: "Alt+4"; enabled: window.submenusActuales.length > 3; onActivated: window.seleccionarSubmodulo(3) }

    // ═══════════════════════ CAPA 1: FONDO AMBIENTAL + CONTENIDO ═══════════════════════
    Item {
        id: backdropContainer
        anchors.fill: parent

        Rectangle {
            anchors.fill: parent
            color: Theme.bg
        }

        // Fondo ambiental con 3 manchas de luz (sección 5.3)
        Canvas {
            id: ambientCanvas
            anchors.fill: parent
            visible: !Theme.reducirTransparencia && Theme.nivelTransparencia > 0.05

            property color cAccent: Theme.accent
            property bool modoClaro: Theme.lightMode
            onCAccentChanged: requestPaint()
            onModoClaroChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                ctx.clearRect(0, 0, width, height)

                const r1 = Math.max(width, height) * 0.48
                const g1 = ctx.createRadialGradient(width * 0.08, height * 0.08, 0, width * 0.08, height * 0.08, r1)
                g1.addColorStop(0.0, Qt.rgba(cAccent.r, cAccent.g, cAccent.b, 0.42))
                g1.addColorStop(1.0, Qt.rgba(cAccent.r, cAccent.g, cAccent.b, 0.0))
                ctx.fillStyle = g1
                ctx.fillRect(0, 0, width, height)

                const r2 = Math.max(width, height) * 0.44
                const g2 = ctx.createRadialGradient(width * 0.90, height * 0.92, 0, width * 0.90, height * 0.92, r2)
                g2.addColorStop(0.0, "rgba(255, 159, 10, 0.38)")
                g2.addColorStop(1.0, "rgba(255, 159, 10, 0.0)")
                ctx.fillStyle = g2
                ctx.fillRect(0, 0, width, height)

                const r3 = Math.max(width, height) * 0.38
                const g3 = ctx.createRadialGradient(width * 0.52, height * 0.04, 0, width * 0.52, height * 0.04, r3)
                g3.addColorStop(0.0, "rgba(255, 45, 85, 0.24)")
                g3.addColorStop(1.0, "rgba(255, 45, 85, 0.0)")
                ctx.fillStyle = g3
                ctx.fillRect(0, 0, width, height)
            }
        }

        // Contenido del módulo activo (pasa por debajo de la barra superior flotante)
        StackLayout {
            id: contenido
            x: sidebar.width
            y: 0
            width: Math.max(0, parent.width - sidebar.width)
            height: parent.height
            currentIndex: window.moduloActual

            VentasView {
                submodulo: window.submoduloVentas
                onIrAInventarioIngreso: {
                    window.submoduloInventario = 1
                    window.seleccionarModulo(1)
                }
            }

            InventarioView {
                submodulo: window.submoduloInventario
                onCambiarSubmodulo: function(nuevoSubmodulo) {
                    window.submoduloInventario = nuevoSubmodulo
                }
                onProductoEnviadoAVenta: function(descripcion) {
                    toast.mostrar(qsTr("Agregado al ticket: ") + descripcion)
                }
            }

            NotificacionesView {
                submodulo: window.submoduloNotificaciones
            }

            ExtensionesView {
                submodulo: window.submoduloExtensiones
            }

            ConfiguracionView {
                submodulo: window.submoduloConfiguracion
            }
        }
    }

    // ═══════════════════════ CAPA 2: CROMO FUNCIONAL (VIDRIO) ═══════════════════════

    component SidebarRow: Item {
        id: rowRoot
        property string icono: ""
        property string titulo: ""
        property string subtitulo: ""
        property bool activo: false
        property bool compacto: window.sidebarCompacto
        property int badgeCount: 0
        property bool badgeError: false
        property string tooltipText: ""

        signal clicked()

        Layout.fillWidth: true
        Layout.preferredHeight: compacto ? 40 : (subtitulo.length > 0 ? 46 : 36)

        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: titulo
        Accessible.description: subtitulo
        Keys.onReturnPressed: rowRoot.clicked()
        Keys.onEnterPressed: rowRoot.clicked()
        Keys.onSpacePressed: rowRoot.clicked()

        ToolTip.visible: rowMouse.containsMouse && (compacto || tooltipText.length > 0)
        ToolTip.delay: 450
        ToolTip.text: tooltipText.length > 0 ? tooltipText : titulo

        scale: rowMouse.pressed ? 0.97 : 1.0
        Behavior on scale {
            enabled: !Theme.reducirMovimiento
            NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
        }

        Rectangle {
            visible: rowRoot.activeFocus
            anchors.fill: parent
            anchors.margins: -3
            radius: Theme.radiusNavRow + 2
            color: "transparent"
            border.width: 2
            border.color: Theme.accent
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusNavRow
            color: rowRoot.activo
                   ? Theme.selectionBg
                   : (rowMouse.containsMouse ? Theme.fill : "transparent")
            Behavior on color {
                enabled: !Theme.reducirMovimiento
                ColorAnimation { duration: Theme.animFast }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: rowRoot.compacto ? 0 : 10
            anchors.rightMargin: rowRoot.compacto ? 0 : 10
            spacing: 10

            Item {
                Layout.preferredWidth: rowRoot.compacto ? rowRoot.width : 22
                Layout.fillHeight: true

                NexoIcon {
                    anchors.centerIn: parent
                    name: rowRoot.icono
                    color: rowRoot.activo ? Theme.accent : Theme.lab2
                }

                Rectangle {
                    visible: rowRoot.compacto && rowRoot.badgeCount > 0
                    width: 8
                    height: 8
                    radius: 4
                    anchors.right: parent.horizontalCenter
                    anchors.rightMargin: -12
                    anchors.top: parent.verticalCenter
                    anchors.topMargin: -11
                    color: rowRoot.badgeError ? Theme.errorText : Theme.accent
                }
            }

            ColumnLayout {
                visible: !rowRoot.compacto
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: rowRoot.titulo
                    font.pixelSize: Theme.fs(13)
                    font.weight: Font.Medium
                    color: rowRoot.activo ? Theme.accent : Theme.lab
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    visible: rowRoot.subtitulo.length > 0
                    text: rowRoot.subtitulo
                    font.pixelSize: Theme.fs(11)
                    font.weight: Font.Normal
                    color: Theme.lab2
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            Rectangle {
                visible: !rowRoot.compacto && rowRoot.badgeCount > 0
                Layout.preferredHeight: 20
                Layout.preferredWidth: Math.max(20, badgeTxt.implicitWidth + 12)
                radius: 10
                color: rowRoot.badgeError ? Theme.errorBadgeBg : Theme.badgeAccentBg

                Text {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: rowRoot.badgeCount > 99 ? "99+" : rowRoot.badgeCount.toString()
                    font.pixelSize: Theme.fs(11)
                    font.weight: Font.DemiBold
                    font.features: ({ "tnum": 1 })
                    color: rowRoot.badgeError ? Theme.errorText : Theme.accent
                }
            }
        }

        MouseArea {
            id: rowMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                rowRoot.forceActiveFocus()
                rowRoot.clicked()
            }
        }
    }

    // ───────────────────── Barra lateral (vidrio, borde a borde) ─────────────────────
    Item {
        id: sidebar
        x: 0
        y: 0
        width: window.anchoSidebar
        height: parent.height
        z: 20

        Behavior on width {
            enabled: !Theme.reducirMovimiento
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }

        GlassSurface {
            anchors.fill: parent
            backdrop: backdropContainer
            sourceX: 0
            sourceY: 0
            radius: 0
            shadowEnabled: false
            topHighlight: false
            rimEnabled: false
        }

        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: 1 / Math.max(1, Screen.devicePixelRatio)
            color: Theme.sep
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 4

            // Identidad: logo 28×28 + "Nexo" 17/600
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                Layout.bottomMargin: 8

                Rectangle {
                    id: logo
                    width: 28
                    height: 28
                    radius: 8
                    color: Theme.accent
                    anchors.verticalCenter: parent.verticalCenter
                    x: window.sidebarCompacto ? Math.round((parent.width - width) / 2) : 8

                    Text {
                        anchors.centerIn: parent
                        text: "N"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: Theme.accentText
                    }
                }

                Text {
                    visible: !window.sidebarCompacto
                    anchors.left: logo.right
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Nexo")
                    font.pixelSize: Theme.fs(17)
                    font.weight: Font.DemiBold
                    color: Theme.lab
                }
            }

            // Módulos principales del núcleo
            Repeater {
                model: window.modulosPrincipales

                delegate: SidebarRow {
                    required property var modelData
                    required property int index
                    icono: modelData.icono
                    titulo: modelData.titulo
                    subtitulo: modelData.subtitulo
                    activo: window.moduloActual === modelData.id
                    tooltipText: modelData.titulo + "  (Ctrl+" + (index + 1) + ")"
                    onClicked: window.seleccionarModulo(modelData.id)
                }
            }

            Item { Layout.fillHeight: true }

            // Secciones transversales ancladas abajo: Notificaciones, Extensiones, Configuración
            SidebarRow {
                icono: "notificaciones"
                titulo: qsTr("Notificaciones")
                subtitulo: notificacionesModel.tieneErroresNoLeidos
                           ? qsTr("Requiere revisión")
                           : qsTr("Eventos de sesión")
                activo: window.moduloActual === 2
                badgeCount: notificacionesModel.noLeidas
                badgeError: notificacionesModel.tieneErroresNoLeidos
                tooltipText: qsTr("Notificaciones  (Ctrl+3)")
                onClicked: window.seleccionarModulo(2)
            }

            SidebarRow {
                icono: "extensiones"
                titulo: qsTr("Extensiones")
                activo: window.moduloActual === 3
                tooltipText: qsTr("Extensiones  (Ctrl+4)")
                onClicked: window.seleccionarModulo(3)
            }

            SidebarRow {
                icono: "configuracion"
                titulo: qsTr("Configuración")
                activo: window.moduloActual === 4
                tooltipText: qsTr("Configuración  (Ctrl+,)")
                onClicked: window.seleccionarModulo(4)
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1 / Math.max(1, Screen.devicePixelRatio)
                Layout.topMargin: 4
                Layout.bottomMargin: 4
                color: Theme.sep
            }

            SidebarRow {
                icono: "comandos"
                titulo: qsTr("Comandos")
                tooltipText: qsTr("Paleta de comandos  (Ctrl+K)")
                onClicked: {
                    commandPalette.acciones = window.construirComandos()
                    commandPalette.abrir()
                }
            }

            SidebarRow {
                visible: window.width >= 920
                icono: "sidebar"
                titulo: window.sidebarForzadoCompacto ? qsTr("Expandir") : qsTr("Contraer")
                tooltipText: qsTr("Contraer o expandir barra lateral  (Ctrl+B)")
                onClicked: window.sidebarForzadoCompacto = !window.sidebarForzadoCompacto
            }
        }
    }

    // ───────────────────── Barra superior flotante (vidrio, cápsula alto 48) ─────────────────────
    Item {
        id: topBar
        x: sidebar.width + 10
        y: 12
        width: Math.max(240, window.width - sidebar.width - 22)
        height: Theme.topBarHeight
        z: 30

        GlassSurface {
            anchors.fill: parent
            backdrop: backdropContainer
            sourceX: topBar.x
            sourceY: topBar.y
            radius: Theme.radiusTopBar
            shadowEnabled: true
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 8
            spacing: 12

            Text {
                text: window.tituloModuloActual
                font.pixelSize: Theme.fs(15)
                font.weight: Font.DemiBold
                color: Theme.lab
                Layout.minimumWidth: 108
            }

            Item { Layout.fillWidth: true }

            SegmentedControl {
                model: window.submenusActuales
                currentIndex: window.submoduloActivo
                onActivated: function(idx) { window.seleccionarSubmodulo(idx) }
            }

            Item { Layout.fillWidth: true }

            // Único elemento con color: "Cobrar $...", abre panel de cobro (devuelta + imprimir factura)
            Item {
                Layout.preferredWidth: Math.max(116, btnCobrar.implicitWidth)
                Layout.preferredHeight: 34

                NexoButton {
                    id: btnCobrar
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: window.moduloActual === 0 && window.submoduloVentas === 0
                    variant: "accent"
                    enabled: ventasController.items.length > 0
                    text: qsTr("Cobrar ") + Theme.formatoCOP(ventasController.total)
                    onClicked: cobrarDialog.abrir(ventasController.total, ventasController.items.length)
                }
            }
        }
    }

    // ───────────────────── Panel de Cobrar (monto recibido, devuelta, imprimir factura) ─────────────────────
    CobrarVentaDialog {
        id: cobrarDialog
        backdrop: backdropContainer
        onCobroConfirmado: function(montoRecibido, devuelta, imprimirFactura) {
            ventasController.confirmarVenta()
            const notaFactura = imprimirFactura
                                ? qsTr("Factura lista para imprimir")
                                : qsTr("Impresión omitida")
            toast.mostrar(qsTr("Devuelta: ") + Theme.formatoCOP(devuelta) + " · " + notaFactura)
        }
    }

    // ───────────────────── Paleta de comandos (Ctrl+K, vidrio) ─────────────────────
    CommandPalette {
        id: commandPalette
        backdrop: backdropContainer
        onComandoEjecutado: function(idComando) {
            window.ejecutarComando(idComando)
        }
    }

    // ───────────────────── Aviso flotante (vidrio, uso puntual) ─────────────────────
    NexoToast {
        id: toast
        backdrop: backdropContainer
    }
}
