import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: root

    property Item backdrop: null
    property real sourceX: x
    property real sourceY: y
    property real radius: Theme.radiusTopBar
    property bool live: true
    property bool shadowEnabled: true
    property bool topHighlight: true
    property bool rimEnabled: true

    readonly property bool useGlass: !Theme.reducirTransparencia && Theme.nivelTransparencia > 0.05 && backdrop !== null && width > 0 && height > 0
    readonly property real effectiveRadius: Math.min(radius, Math.min(width, height) / 2)

    // Sombra suave solo en superficies de vidrio (sección 5.1 y 10)
    RectangularShadow {
        anchors.fill: parent
        visible: root.shadowEnabled && root.width > 0 && root.height > 0
        radius: root.effectiveRadius
        blur: Theme.lightMode ? 26 : 32
        spread: 0
        offset: Qt.vector2d(0, Theme.lightMode ? 10 : 12)
        color: Theme.glassShadow
        z: -1
    }

    // Respaldo opaco cuando "Reducir transparencia" está activo o no hay backdrop
    Rectangle {
        anchors.fill: parent
        visible: !root.useGlass
        radius: root.effectiveRadius
        color: Theme.solid
        border.width: 1 / Math.max(1, Screen.devicePixelRatio)
        border.color: Theme.sep
    }

    // Captura del fondo detrás del vidrio (desactivada si no es visible o si live=false)
    ShaderEffectSource {
        id: backdropSource
        visible: false
        sourceItem: root.useGlass ? root.backdrop : null
        sourceRect: Qt.rect(root.sourceX, root.sourceY, root.width, root.height)
        live: root.useGlass && root.live && root.visible
        hideSource: false
        smooth: true
    }

    // Máscara redondeada para el desenfoque
    Rectangle {
        id: glassMask
        anchors.fill: parent
        radius: root.effectiveRadius
        color: "#ffffff"
        visible: false
        layer.enabled: true
        layer.smooth: true
    }

    // Desenfoque + saturación 180 % (sección 5.1)
    MultiEffect {
        anchors.fill: parent
        visible: root.useGlass
        source: backdropSource
        blurEnabled: true
        blur: 1.0
        blurMax: 48
        saturation: 0.8
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: glassMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 0.05
    }

    // Tinte traslúcido del vidrio regular
    Rectangle {
        anchors.fill: parent
        visible: root.useGlass
        radius: root.effectiveRadius
        color: Theme.glassTint
    }

    // Brillo superior interior de 1 px (sección 5.1 y 10)
    Rectangle {
        visible: root.useGlass && root.topHighlight && root.width > root.effectiveRadius * 2 + 8
        anchors.top: parent.top
        anchors.topMargin: 1
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Math.max(8, root.effectiveRadius * 0.65)
        anchors.rightMargin: Math.max(8, root.effectiveRadius * 0.65)
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.2; color: Theme.glassHighlight }
            GradientStop { position: 0.8; color: Theme.glassHighlight }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Aro de luz de 1 px a 135° con 4 paradas (sección 5.1 y 10)
    Shape {
        id: rimShape
        anchors.fill: parent
        visible: root.useGlass && root.rimEnabled && width > 2 && height > 2
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeWidth: 1
            strokeGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: rimShape.width
                y2: rimShape.height
                GradientStop { position: 0.0; color: Theme.glassRim0 }
                GradientStop { position: 0.32; color: Theme.glassRimMid }
                GradientStop { position: 0.68; color: Theme.glassRimMid }
                GradientStop { position: 1.0; color: Theme.glassRim1 }
            }

            PathRectangle {
                x: 0.5
                y: 0.5
                width: Math.max(1, rimShape.width - 1)
                height: Math.max(1, rimShape.height - 1)
                radius: Math.max(0, root.effectiveRadius - 0.5)
            }
        }
    }
}
