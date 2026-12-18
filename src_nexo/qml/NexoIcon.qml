import QtQuick

Canvas {
    id: icon
    property string name: ""
    property color color: Theme.lab
    property real strokeWidth: 1.7

    implicitWidth: 18
    implicitHeight: 18
    width: implicitWidth
    height: implicitHeight
    antialiasing: true

    onNameChanged: requestPaint()
    onColorChanged: requestPaint()
    onStrokeWidthChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.clearRect(0, 0, width, height)

        const scaleX = width / 24.0
        const scaleY = height / 24.0
        ctx.save()
        ctx.scale(scaleX, scaleY)
        ctx.strokeStyle = icon.color
        ctx.fillStyle = icon.color
        ctx.lineWidth = icon.strokeWidth * (24.0 / Math.max(12.0, width))
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        if (name === "ventas") {
            // Bolsa / comprobante comercial
            ctx.beginPath()
            ctx.moveTo(6, 7)
            ctx.lineTo(18, 7)
            ctx.lineTo(19.5, 20)
            ctx.lineTo(4.5, 20)
            ctx.closePath()
            ctx.stroke()

            ctx.beginPath()
            ctx.arc(12, 7, 3.2, Math.PI, 0, false)
            ctx.stroke()
        } else if (name === "inventario") {
            // Caja isométrica de inventario
            ctx.beginPath()
            ctx.moveTo(12, 3)
            ctx.lineTo(20, 7.2)
            ctx.lineTo(20, 16.8)
            ctx.lineTo(12, 21)
            ctx.lineTo(4, 16.8)
            ctx.lineTo(4, 7.2)
            ctx.closePath()
            ctx.stroke()

            ctx.beginPath()
            ctx.moveTo(4, 7.2)
            ctx.lineTo(12, 11.4)
            ctx.lineTo(20, 7.2)
            ctx.moveTo(12, 11.4)
            ctx.lineTo(12, 21)
            ctx.stroke()
        } else if (name === "notificaciones") {
            // Campana
            ctx.beginPath()
            ctx.moveTo(18, 16)
            ctx.lineTo(6, 16)
            ctx.lineTo(7.4, 13.8)
            ctx.lineTo(7.4, 9.6)
            ctx.arc(12, 9.6, 4.6, Math.PI, 0, false)
            ctx.lineTo(16.6, 13.8)
            ctx.closePath()
            ctx.stroke()

            ctx.beginPath()
            ctx.arc(12, 18.5, 1.8, 0, Math.PI, false)
            ctx.stroke()
        } else if (name === "tema-oscuro") {
            // Luna creciente
            ctx.beginPath()
            ctx.arc(12.5, 12.2, 6.8, 0.35 * Math.PI, 1.65 * Math.PI, false)
            ctx.quadraticCurveTo(11.5, 12.2, 15.6, 18.2)
            ctx.stroke()
        } else if (name === "tema-claro") {
            // Sol
            ctx.beginPath()
            ctx.arc(12, 12, 4.0, 0, Math.PI * 2, false)
            ctx.stroke()
            const rays = [0, 45, 90, 135, 180, 225, 270, 315]
            for (let i = 0; i < rays.length; i++) {
                const a = rays[i] * Math.PI / 180.0
                ctx.beginPath()
                ctx.moveTo(12 + Math.cos(a) * 6.8, 12 + Math.sin(a) * 6.8)
                ctx.lineTo(12 + Math.cos(a) * 9.0, 12 + Math.sin(a) * 9.0)
                ctx.stroke()
            }
        } else if (name === "comandos") {
            // Símbolo de comandos / búsqueda rápida
            ctx.beginPath()
            ctx.arc(10.8, 10.8, 6.2, 0, Math.PI * 2, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(15.4, 15.4)
            ctx.lineTo(20, 20)
            ctx.stroke()
        } else if (name === "sidebar") {
            // Barra lateral
            ctx.beginPath()
            ctx.roundedRect(3.5, 4.5, 17, 15, 3, 3)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(9.2, 4.5)
            ctx.lineTo(9.2, 19.5)
            ctx.stroke()
        } else if (name === "mas") {
            ctx.beginPath()
            ctx.moveTo(12, 6)
            ctx.lineTo(12, 18)
            ctx.moveTo(6, 12)
            ctx.lineTo(18, 12)
            ctx.stroke()
        } else if (name === "menos") {
            ctx.beginPath()
            ctx.moveTo(6, 12)
            ctx.lineTo(18, 12)
            ctx.stroke()
        } else if (name === "cerrar") {
            ctx.beginPath()
            ctx.moveTo(7, 7)
            ctx.lineTo(17, 17)
            ctx.moveTo(17, 7)
            ctx.lineTo(7, 17)
            ctx.stroke()
        } else if (name === "check") {
            ctx.beginPath()
            ctx.moveTo(5.5, 12.5)
            ctx.lineTo(10, 17)
            ctx.lineTo(18.5, 7.5)
            ctx.stroke()
        } else if (name === "facturacion") {
            // Comprobante / factura con líneas
            ctx.beginPath()
            ctx.roundedRect(5, 3.5, 14, 17, 2.2, 2.2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(8.5, 8.2)
            ctx.lineTo(15.5, 8.2)
            ctx.moveTo(8.5, 12.0)
            ctx.lineTo(15.5, 12.0)
            ctx.moveTo(8.5, 15.8)
            ctx.lineTo(13.0, 15.8)
            ctx.stroke()
        } else if (name === "extensiones") {
            // Cuadrícula modular (extensiones)
            ctx.beginPath()
            ctx.roundedRect(3.8, 3.8, 7.0, 7.0, 1.8, 1.8)
            ctx.roundedRect(13.2, 3.8, 7.0, 7.0, 1.8, 1.8)
            ctx.roundedRect(3.8, 13.2, 7.0, 7.0, 1.8, 1.8)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(16.7, 13.5)
            ctx.lineTo(16.7, 20.0)
            ctx.moveTo(13.5, 16.7)
            ctx.lineTo(20.0, 16.7)
            ctx.stroke()
        } else if (name === "configuracion") {
            // Deslizadores de personalización / configuración
            ctx.beginPath()
            ctx.moveTo(4, 7)
            ctx.lineTo(20, 7)
            ctx.moveTo(4, 12)
            ctx.lineTo(20, 12)
            ctx.moveTo(4, 17)
            ctx.lineTo(20, 17)
            ctx.stroke()

            ctx.beginPath()
            ctx.arc(9, 7, 2.1, 0, Math.PI * 2, false)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(15, 12, 2.1, 0, Math.PI * 2, false)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(10.5, 17, 2.1, 0, Math.PI * 2, false)
            ctx.fill()
        } else if (name === "error") {
            ctx.beginPath()
            ctx.arc(12, 12, 8.2, 0, Math.PI * 2, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(12, 8)
            ctx.lineTo(12, 12.8)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(12, 16, 0.9, 0, Math.PI * 2, false)
            ctx.fill()
        }

        ctx.restore()
    }
}
