import QtQuick
import QtCore
import QtQuick.Layouts
import QtQuick.Controls.Basic

ApplicationWindow {
    id: win
    visible: true
    title: "Nexo"
    width: 1100
    height: 720
    minimumWidth: 780
    minimumHeight: 540
    readonly property real textScale: 1 + Math.max(0, prefs.zoomIndex) / 4
    readonly property int scaledSize: Math.round(20 * textScale)
    // Cada rol tipográfico crece a partir de la misma escala de referencia.
    readonly property int growth: scaledSize - 20
    readonly property int navigationSize: 20 + Math.round(growth * 0.4)
    readonly property int panelWidth: Math.round(Math.min(win.width * 0.28, 262 + growth * 2))
    readonly property int headingSize: 22 + Math.round(growth * 0.5)
    readonly property int controlSize: 16 + Math.round(growth * 0.25)
    readonly property int detailSize: 15 + Math.round(growth * 0.35)
    readonly property int badgeSize: 14 + Math.round(growth * 0.2)
    readonly property int iconSize: 20 + Math.round(growth * 0.2)
    font.pixelSize: 20
    Settings {
        id: prefs
        property bool dark: false
        property int zoomIndex: -1
        property int transparency: -1
        property bool reduceMotion: false
        property int tint: 0
        property bool compact: false
        property int start: 0
    }
    readonly property var colors: ["#007aff", "#30a46c", "#ff9500", "#ff2d55", "#af52de"]
    readonly property color actionColor: ["#0064d3", "#157449", "#a95500", "#c81b49", "#8136b1"][prefs.tint]
    readonly property color accent: prefs.dark ? Qt.tint(colors[prefs.tint], "#24ffffff") : colors[prefs.tint]
    readonly property color selection: Qt.alpha(accent, 0.16)
    readonly property color ink: prefs.dark ? "#ffffff" : "#1c1c1e"
    readonly property color secondary: prefs.dark ? "#aeaeb2" : "#626267"
    readonly property color fill: prefs.dark ? "#52787880" : "#24787880"
    readonly property color card: prefs.dark ? "#2c2c2e" : "#ffffff"
    readonly property color solidColor: prefs.dark ? "#2a2a2d" : "#f7f7fa"
    readonly property color red: prefs.dark ? "#ff6961" : "#c9261c"
    color: prefs.dark ? "#1c1c1e" : "#f2f2f7"
    palette.windowText: ink
    palette.text: ink
    palette.buttonText: ink
    palette.highlight: accent
    readonly property var menuItems: [["Ventas", "Caja e historial", "▱"], ["Inventario", "Productos y existencias", "◇"], ["Registros", "Actividad comercial", "≡"], ["Notificaciones", "Actividad reciente", "◉"], ["Configuración", "Espacio de trabajo", "⚙"], ["Gestión de extensiones", "Capacidades integradas", "⊞"]]
    property int page: 0
    Component.onCompleted: {
        if (prefs.zoomIndex < 0) {
            const previous = Number(prefs.value("scaleIndex", 2));
            const pixels = Math.round(13 * (1 + previous / 4));
            prefs.zoomIndex = Math.max(0, Math.min(8, Math.round((pixels / 20 - 1) * 4)));
        }
        if (prefs.transparency < 0)
            prefs.transparency = String(prefs.value("solid", false)) === "true" ? 0 : 50;
        page = prefs.start;
    }
    property int unread: pos.events.filter(e => !e.seen).length
    function money(value) {
        return "$ " + Number(value).toLocaleString(Qt.locale("es_CO"), "f", 0);
    }
    function matches(p, s) {
        return (p.name + " " + p.code).toLowerCase().includes(s.trim().toLowerCase());
    }
    function dismissNotice() {
        timer.stop();
    }
    function tell(message, failed = false) {
        notice.text = message;
        notice.color = failed ? win.red : win.ink;
        timer.restart();
    }
    Connections {
        target: pos
        function onCompleted(action, error) {
            win.tell(error || action + " · Confirmado", !!error);
        }
    }
    Canvas {
        anchors.fill: parent
        property color tint: win.accent
        onTintChanged: requestPaint()
        onPaint: {
            let c = getContext("2d");
            c.clearRect(0, 0, width, height);
            for (let light of [[0, 0, tint, 0.42], [width, height, "#ff9f0a", 0.38], [width / 2, 0, "#ff2d55", 0.24]]) {
                let [x, y, hue, alpha] = light;
                let g = c.createRadialGradient(x, y, 0, x, y, width * 0.6);
                g.addColorStop(0, Qt.alpha(hue, alpha));
                g.addColorStop(1, Qt.alpha(hue, 0));
                c.fillStyle = g;
                c.fillRect(0, 0, width, height);
            }
        }
    }
    Glass {
        id: sidebar
        width: Math.min(win.width * 0.40, (prefs.compact ? 280 : 296) + win.growth * 2.5)
        height: parent.height
        radius: 0
        Flickable {
            id: menuScroll
            anchors.fill: parent
            clip: true
            contentWidth: width
            contentHeight: navigation.height + 20
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            ColumnLayout {
                id: navigation
                x: 10
                y: 10
                width: menuScroll.width - 20
                height: Math.max(menuScroll.height - 20, implicitHeight)
                spacing: 3
                RowLayout {
                    Layout.leftMargin: 9
                    Layout.preferredHeight: 54 + win.growth * 0.35
                    spacing: 10
                    Rectangle {
                        radius: 8
                        color: win.accent
                        implicitWidth: win.iconSize + 10
                        implicitHeight: win.iconSize + 10
                        Caption {
                            anchors.centerIn: parent
                            text: "N"
                            color: "white"
                            font.pixelSize: win.iconSize - 2
                            font.weight: Font.DemiBold
                        }
                    }
                    Caption {
                        text: "Nexo"
                        font.pixelSize: win.navigationSize
                        font.weight: Font.DemiBold
                    }
                }
                Repeater {
                    model: win.menuItems
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: index === 3
                        Item {
                            visible: index === 3
                            Layout.fillHeight: true
                        }
                        ItemDelegate {
                            id: nav
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.max(60, implicitContentHeight + 16)
                            onActiveFocusChanged: if (activeFocus) {
                                let top = mapToItem(navigation, 0, 0).y;
                                if (top < menuScroll.contentY)
                                    menuScroll.contentY = top;
                                else if (top + height + 20 > menuScroll.contentY + menuScroll.height)
                                    menuScroll.contentY = top + height + 20 - menuScroll.height;
                            }
                            Accessible.name: modelData[0]
                            onClicked: win.page = index
                            Keys.onReturnPressed: click()
                            scale: down && !prefs.reduceMotion ? 0.97 : 1
                            background: Rectangle {
                                radius: 10
                                color: win.page === index ? win.selection : nav.hovered ? win.fill : "transparent"
                                border.color: win.accent
                                border.width: nav.visualFocus ? 2 : 0
                            }
                            contentItem: RowLayout {
                                spacing: 9
                                Caption {
                                    text: modelData[2]
                                    font.pixelSize: win.iconSize
                                    Layout.preferredWidth: win.iconSize + 2
                                    color: win.page === index ? win.accent : win.secondary
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Caption {
                                        text: modelData[0]
                                        objectName: "menuTitle" + index
                                        font.pixelSize: win.navigationSize
                                        fontSizeMode: Text.HorizontalFit
                                        minimumPixelSize: 18
                                        Layout.preferredHeight: contentHeight
                                        wrapMode: Text.WordWrap
                                        elide: Text.ElideNone
                                        Layout.fillWidth: true
                                    }
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Caption {
                                            text: modelData[1]
                                            Layout.fillWidth: true
                                            wrapMode: Text.Wrap
                                            elide: Text.ElideNone
                                            muted: true
                                            font.pixelSize: win.detailSize - 1
                                        }
                                        Rectangle {
                                            visible: index === 3 && win.unread > 0
                                            color: win.accent
                                            radius: 10
                                            implicitWidth: count.implicitWidth + 12
                                            implicitHeight: count.implicitHeight + 4
                                            Caption {
                                                id: count
                                                anchors.centerIn: parent
                                                text: win.unread
                                                color: "white"
                                                font.pixelSize: win.badgeSize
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
    }
    Flickable {
        id: workspace
        anchors {
            left: sidebar.right
            leftMargin: 10
            right: parent.right
            top: parent.top
            bottom: parent.bottom
            margins: 12
        }
        clip: true
        contentWidth: pages.width
        contentHeight: pages.height
        ScrollBar.vertical: ScrollBar {}
        ScrollBar.horizontal: ScrollBar {}
        interactive: contentWidth > width || contentHeight > height
        onContentWidthChanged: returnToBounds()
        onContentHeightChanged: returnToBounds()
        StackLayout {
            id: pages
            readonly property bool splitView: win.page === 1 || (win.page === 0 && !salesPage.consulting)
            width: Math.max(workspace.width, splitView ? 462 + win.growth * 5 : 0)
            height: Math.max(workspace.height, splitView ? 504 + win.growth * 3 : 0)
            currentIndex: win.page
            Sales {
                id: salesPage
            }
            Inventory {}
            Activity {}
            Activity {
                notifications: true
            }
            Preferences {}
            Activity {
                extensions: true
            }
        }
    }
    Glass {
        parent: Overlay.overlay
        z: 10000
        visible: timer.running
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: Math.min(parent.width - 40, notice.implicitWidth + 40)
        height: notice.contentHeight + 18
        Caption {
            id: notice
            font.pixelSize: win.controlSize
            anchors.centerIn: parent
            width: parent.width - 32
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }
        Timer {
            id: timer
            interval: 2400
        }
    }
}
