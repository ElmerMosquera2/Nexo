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
    // 0 = Ventas (Home), 1 = Inventario, 2 = Facturación (Extensión obligatoria),
    // 3 = Notificaciones, 4 = Extensiones, 5 = Configuración
    property int moduloActual: 0
    property int submoduloVentas: 0          // 0: Venta, 1: Devolución, 2: Consulta, 3: Historial
    property int submoduloInventario: 0      // 0: Catálogo, 1: Ingreso, 2: Actualización
    property int submoduloFacturacion: 0     // 0: Emitir, 1: Facturas, 2: Anulación, 3: Estilo
    property int submoduloNotificaciones: 0  // 0: Todas, 1: Errores
    property int submoduloExtensiones: 0     // 0: Instaladas, 1: Activas, 2: Explorar
    property int submoduloConfiguracion: 0   // 0: Apariencia, 1: Comercio, 2: Sistema

    // Estado transitorio para impresión real y facturación automática tras cobrar/devolver
    property bool facturaPendienteImprimir: false
    property var itemsPendientesFactura: []
    property var extrasPendientesImpresion: ({})
    property bool devolucionPendienteImprimir: false
    property bool facturaManualPendienteImprimir: false

    // Barra lateral (crece con la fuente para no truncar opciones, colapsable con Ctrl+B)
    property bool sidebarForzadoCompacto: false
    readonly property bool sidebarCompacto: sidebarForzadoCompacto || width < 920
    readonly property int anchoSidebar: sidebarCompacto ? 68 : Math.max(216, Math.round(216 * Math.max(1.0, Theme.escalaFuente * 0.96)))

    readonly property var modulosPrincipales: [
        { id: 0, titulo: qsTr("Ventas"), subtitulo: qsTr("Operaciones y cobro"), icono: "ventas" },
        { id: 1, titulo: qsTr("Inventario"), subtitulo: qsTr("Catálogo y escritura"), icono: "inventario" },
        { id: 2, titulo: qsTr("Facturación"), subtitulo: qsTr("Extensión · Estilo y emisión"), icono: "facturacion" }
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

    readonly property var submenusFacturacion: [
        { id: 0, titulo: qsTr("Emitir") },
        { id: 1, titulo: qsTr("Facturas") },
        { id: 2, titulo: qsTr("Anulación") },
        { id: 3, titulo: qsTr("Estilo") }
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
        if (moduloActual === 2) return submenusFacturacion
        if (moduloActual === 3) return submenusNotificaciones
        if (moduloActual === 4) return submenusExtensiones
        return submenusConfiguracion
    }

    readonly property int submoduloActivo: {
        if (moduloActual === 0) return submoduloVentas
        if (moduloActual === 1) return submoduloInventario
        if (moduloActual === 2) return submoduloFacturacion
        if (moduloActual === 3) return submoduloNotificaciones
        if (moduloActual === 4) return submoduloExtensiones
        return submoduloConfiguracion
    }

    readonly property string tituloModuloActual: {
        if (moduloActual === 0) return qsTr("Ventas")
        if (moduloActual === 1) return qsTr("Inventario")
        if (moduloActual === 2) return qsTr("Facturación")
        if (moduloActual === 3) return qsTr("Notificaciones")
        if (moduloActual === 4) return qsTr("Extensiones")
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
            ventasController.buscar("")
            facturacionController.recargar()
        } else if (indice === 3) {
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
            submoduloFacturacion = indice
            if (indice === 0) ventasController.buscar("")
            facturacionController.recargar()
        } else if (moduloActual === 3) {
            submoduloNotificaciones = indice
        } else if (moduloActual === 4) {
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
            { id: "nav:fact:0", titulo: qsTr("Ir a Facturación › Emitir"), subtitulo: qsTr("Emitir nueva factura"), atajo: "Ctrl+3" },
            { id: "nav:fact:1", titulo: qsTr("Ir a Facturación › Facturas"), subtitulo: qsTr("Listado de facturas"), atajo: "" },
            { id: "nav:fact:3", titulo: qsTr("Ir a Facturación › Estilo"), subtitulo: qsTr("Escoger estilo de factura"), atajo: "" },
            { id: "nav:notif", titulo: qsTr("Ir a Notificaciones"), subtitulo: qsTr("Confirmaciones y errores de sesión"), atajo: "Ctrl+4" },
            { id: "nav:ext", titulo: qsTr("Ir a Extensiones"), subtitulo: qsTr("Módulos y complementos extensibles"), atajo: "Ctrl+5" },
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
        } else if (idComando.startsWith("nav:fact:")) {
            seleccionarModulo(2)
            seleccionarSubmodulo(parseInt(idComando.split(":")[2]))
        } else if (idComando === "nav:notif") {
            seleccionarModulo(3)
        } else if (idComando === "nav:ext") {
            seleccionarModulo(4)
        } else if (idComando === "nav:config") {
            seleccionarModulo(5)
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
            if (window.moduloActual === 3) {
                notificacionesModel.marcarTodasLeidas()
            }
        }
    }

    // Al confirmarse venta o devolución: toda venta genera su factura obligatoria (se imprima o no el ticket)
    Connections {
        target: ventasController
        function onOperacionConfirmada(idOperacion) {
            if (idOperacion.startsWith("VENTA-")) {
                const itemsSnap = window.itemsPendientesFactura
                const extrasSnap = window.extrasPendientesImpresion
                const debeImprimir = window.facturaPendienteImprimir
                window.facturaPendienteImprimir = false
                window.itemsPendientesFactura = []
                window.extrasPendientesImpresion = ({})
                if (itemsSnap && itemsSnap.length > 0) {
                    facturacionController.emitirDesdeVenta(idOperacion, itemsSnap)
                }
                if (debeImprimir) {
                    impresionController.imprimirOperacion(idOperacion, extrasSnap)
                }
            } else if (idOperacion.startsWith("DEVOLUCION-") && window.devolucionPendienteImprimir) {
                window.devolucionPendienteImprimir = false
                impresionController.imprimirOperacion(idOperacion, {})
            }
        }
    }

    Connections {
        target: facturacionController
        function onOperacionConfirmada(idOperacion) {
            if (idOperacion.startsWith("FACTURA-") && window.facturaManualPendienteImprimir) {
                window.facturaManualPendienteImprimir = false
                impresionController.imprimirOperacion(idOperacion, {})
            }
        }
    }

    // ─────────────────────────── Atajos (sección 9) ───────────────────────────
    Shortcut { sequence: "Ctrl+1"; onActivated: window.seleccionarModulo(0) }
    Shortcut { sequence: "Ctrl+2"; onActivated: window.seleccionarModulo(1) }
    Shortcut { sequence: "Ctrl+3"; onActivated: window.seleccionarModulo(2) }
    Shortcut { sequence: "Ctrl+4"; onActivated: window.seleccionarModulo(3) }
    Shortcut { sequence: "Ctrl+5"; onActivated: window.seleccionarModulo(4) }
    Shortcut { sequence: "Ctrl+,"; onActivated: window.seleccionarModulo(5) }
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
                onSolicitarImpresion: function(idOperacion) {
                    confirmarImpresionDialog.abrir(idOperacion)
                }
                onDevolucionSolicitada: function(idVentaOrigen, imprimirComprobante) {
                    window.devolucionPendienteImprimir = imprimirComprobante
                    ventasController.confirmarDevolucion(idVentaOrigen)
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

            FacturacionView {
                submodulo: window.submoduloFacturacion
                onCambiarSubmodulo: function(nuevoSubmodulo) {
                    window.submoduloFacturacion = nuevoSubmodulo
                }
                onSolicitarImpresion: function(idOperacion) {
                    confirmarImpresionDialog.abrir(idOperacion)
                }
                onEmitirEImprimirSolicitado: function(idVenta, cliente, doc, contacto, notas, imprimir) {
                    window.facturaManualPendienteImprimir = imprimir
                    facturacionController.emitirSobreVenta(idVenta, cliente, doc, contacto, notas)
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
        Layout.preferredHeight: compacto ? 42 : Math.max(38, rowTextCol.implicitHeight + 16)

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
                id: rowTextCol
                visible: !rowRoot.compacto
                Layout.fillWidth: true
                spacing: 1

                Text {
                    text: rowRoot.titulo
                    font.pixelSize: Theme.fs13
                    font.weight: Font.Medium
                    color: rowRoot.activo ? Theme.accent : Theme.lab
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    visible: rowRoot.subtitulo.length > 0
                    text: rowRoot.subtitulo
                    font.pixelSize: Theme.fs11
                    font.weight: Font.Normal
                    color: Theme.lab2
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            Rectangle {
                visible: !rowRoot.compacto && rowRoot.badgeCount > 0
                Layout.preferredHeight: Math.max(20, badgeTxt.implicitHeight + 6)
                Layout.preferredWidth: Math.max(20, badgeTxt.implicitWidth + 12)
                radius: Layout.preferredHeight / 2
                color: rowRoot.badgeError ? Theme.errorBadgeBg : Theme.badgeAccentBg

                Text {
                    id: badgeTxt
                    anchors.centerIn: parent
                    text: rowRoot.badgeCount > 99 ? "99+" : rowRoot.badgeCount.toString()
                    font.pixelSize: Theme.fs11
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

        Flickable {
            id: sidebarScroll
            anchors.fill: parent
            contentWidth: width
            contentHeight: Math.max(height, sideCol.implicitHeight + 20)
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: sideCol
                x: 10
                y: 10
                width: sidebarScroll.width - 20
                height: Math.max(sidebarScroll.height - 20, implicitHeight)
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
                        font.pixelSize: Theme.fs15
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
                    font.pixelSize: Theme.fs17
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
                activo: window.moduloActual === 3
                badgeCount: notificacionesModel.noLeidas
                badgeError: notificacionesModel.tieneErroresNoLeidos
                tooltipText: qsTr("Notificaciones  (Ctrl+4)")
                onClicked: window.seleccionarModulo(3)
            }

            SidebarRow {
                icono: "extensiones"
                titulo: qsTr("Extensiones")
                activo: window.moduloActual === 4
                tooltipText: qsTr("Extensiones  (Ctrl+5)")
                onClicked: window.seleccionarModulo(4)
            }

            SidebarRow {
                icono: "configuracion"
                titulo: qsTr("Configuración")
                activo: window.moduloActual === 5
                tooltipText: qsTr("Configuración  (Ctrl+,)")
                onClicked: window.seleccionarModulo(5)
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
    }

    // ───────────────────── Barra superior flotante (vidrio, cápsula adaptable) ─────────────────────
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
            anchors.rightMargin: 10
            spacing: 12

            Text {
                id: tituloModuloTxt
                text: window.tituloModuloActual
                font.pixelSize: Theme.fs15
                font.weight: Font.DemiBold
                color: Theme.lab
                Layout.preferredWidth: implicitWidth
            }

            Item { Layout.fillWidth: true }

            SegmentedControl {
                model: window.submenusActuales
                currentIndex: window.submoduloActivo
                Layout.maximumWidth: Math.max(
                    180,
                    topBar.width - tituloModuloTxt.implicitWidth - (btnCobrar.visible ? btnCobrar.implicitWidth + 16 : 0) - 56
                )
                onActivated: function(idx) { window.seleccionarSubmodulo(idx) }
            }

            Item { Layout.fillWidth: true }

            // Único elemento con color: "Cobrar $...", abre panel de cobro (devuelta + imprimir factura)
            Item {
                Layout.preferredWidth: btnCobrar.visible ? btnCobrar.implicitWidth : 0
                Layout.preferredHeight: btnCobrar.implicitHeight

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
            window.facturaPendienteImprimir = imprimirFactura
            window.itemsPendientesFactura = ventasController.items
            window.extrasPendientesImpresion = { "montoRecibido": montoRecibido, "devuelta": devuelta }
            ventasController.confirmarVenta()
            const notaFactura = imprimirFactura
                                ? qsTr("Imprimiendo ticket")
                                : qsTr("Ticket omitido · Factura registrada")
            toast.mostrar(qsTr("Devuelta: ") + Theme.formatoCOP(devuelta) + " · " + notaFactura)
        }
    }

    // ───────────────────── Menú de confirmación de impresión (Historial y Facturas) ─────────────────────
    ConfirmarImpresionDialog {
        id: confirmarImpresionDialog
        backdrop: backdropContainer
        onImpresionConfirmada: function(idOperacion) {
            if (impresionController.imprimirOperacion(idOperacion, {})) {
                toast.mostrar(qsTr("Enviado a impresión: ") + idOperacion)
            }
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
