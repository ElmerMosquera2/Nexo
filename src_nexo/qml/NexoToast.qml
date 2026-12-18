import QtQuick

// Aviso flotante de vidrio para retroalimentación inmediata de interfaz (sección 6).
// No reemplaza a la Sección de Notificaciones (REQ-3) para eventos de la cola.
Item {
    id: root

    property Item backdrop: null
    property string mensaje: ""
    property bool activo: false

    function mostrar(texto) {
        mensaje = texto
        activo = true
        ocultarTimer.restart()
    }

    z: 80
    width: Math.min(parent ? parent.width - 48 : 360, toastLabel.implicitWidth + 36)
    height: Math.max(38, toastLabel.implicitHeight + 18)
    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: parent ? (activo ? parent.height - height - 20 : parent.height + 16) : 0
    opacity: activo ? 1.0 : 0.0
    visible: opacity > 0.01

    Accessible.role: Accessible.AlertMessage
    Accessible.name: mensaje

    Behavior on y {
        enabled: !Theme.reducirMovimiento
        NumberAnimation {
            duration: Theme.animSpring
            easing.type: Easing.OutBack
            easing.overshoot: 0.7
        }
    }

    Behavior on opacity {
        enabled: !Theme.reducirMovimiento
        NumberAnimation { duration: Theme.animFast }
    }

    Timer {
        id: ocultarTimer
        interval: 2400
        onTriggered: root.activo = false
    }

    GlassSurface {
        anchors.fill: parent
        backdrop: root.backdrop
        sourceX: root.x
        sourceY: root.y
        radius: height / 2
        live: root.visible
        shadowEnabled: true
    }

    Text {
        id: toastLabel
        anchors.centerIn: parent
        text: root.mensaje
        font.pixelSize: Theme.fs13
        font.weight: Font.Medium
        color: Theme.lab
    }
}
