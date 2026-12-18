import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Effects

Item {
    id: root

    // Lista de objetos { id, titulo }
    property var model: []
    property int currentIndex: 0

    signal activated(int index)

    readonly property int count: model ? model.length : 0
    readonly property int trackPadding: 2
    readonly property real segmentWidth: count > 0 ? (width - trackPadding * 2) / count : 0
    readonly property int anchoPorSegmento: Math.max(92, Math.round(Theme.fs13 * 7.6) + 18)

    implicitHeight: Math.max(32, Theme.fs13 + 18 + trackPadding * 2)
    implicitWidth: Math.max(180, count * anchoPorSegmento + trackPadding * 2)

    // Pista cápsula en color fill (sección 6: Control segmentado)
    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Theme.fill
    }

    // Piloto deslizante de color card con sombra sutil
    Item {
        id: thumbContainer
        visible: root.count > 0 && root.currentIndex >= 0 && root.currentIndex < root.count
        y: root.trackPadding
        height: root.height - root.trackPadding * 2
        width: Math.max(0, root.segmentWidth)
        x: root.trackPadding + Math.max(0, root.currentIndex) * root.segmentWidth

        Behavior on x {
            enabled: !Theme.reducirMovimiento
            SpringAnimation {
                spring: 4.5
                damping: 0.38
                mass: 0.35
                epsilon: 0.25
            }
        }

        RectangularShadow {
            anchors.fill: thumb
            radius: thumb.radius
            blur: 5
            spread: 0
            offset: Qt.vector2d(0, 1)
            color: Qt.rgba(0, 0, 0, Theme.lightMode ? 0.18 : 0.36)
        }

        Rectangle {
            id: thumb
            anchors.fill: parent
            radius: height / 2
            color: Theme.card
        }
    }

    Row {
        anchors.fill: parent
        anchors.margins: root.trackPadding
        spacing: 0

        Repeater {
            model: root.model

            delegate: Item {
                id: segItem
                required property var modelData
                required property int index

                readonly property bool activo: root.currentIndex === index

                width: root.segmentWidth
                height: root.height - root.trackPadding * 2

                activeFocusOnTab: true
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData.titulo
                Keys.onReturnPressed: root.activated(index)
                Keys.onEnterPressed: root.activated(index)
                Keys.onSpacePressed: root.activated(index)
                Keys.onLeftPressed: {
                    if (index > 0) root.activated(index - 1)
                }
                Keys.onRightPressed: {
                    if (index < root.count - 1) root.activated(index + 1)
                }

                ToolTip.visible: segMouse.containsMouse
                ToolTip.delay: 650
                ToolTip.text: modelData.titulo + "  (Alt+" + (index + 1) + ")"

                // Anillo de foco visible (2 px acento, separado 2 px)
                Rectangle {
                    visible: segItem.activeFocus
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: height / 2
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.accent
                }

                Text {
                    anchors.centerIn: parent
                    width: Math.max(0, parent.width - 14)
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: segItem.modelData.titulo
                    font.pixelSize: Theme.fs13
                    font.weight: Font.Medium
                    color: segItem.activo ? Theme.lab : Theme.lab2

                    Behavior on color {
                        enabled: !Theme.reducirMovimiento
                        ColorAnimation { duration: Theme.animFast }
                    }
                }

                MouseArea {
                    id: segMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        segItem.forceActiveFocus()
                        root.activated(segItem.index)
                    }
                }
            }
        }
    }
}
