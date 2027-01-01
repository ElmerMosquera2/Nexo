import QtQuick
import QtQuick.Layouts

Glass {
    id: bar
    property var tabs: []
    property int current: 0
    readonly property int tabWidth: Math.round(5.1 * win.controlSize + 24)
    readonly property int tabHeight: Math.max(34, Math.ceil(win.controlSize * 1.3) + 10)
    property string action
    property bool available: true
    signal triggered
    property int titleSize: win.headingSize
    implicitHeight: Math.max(50, tabHeight + 16, titleSize + 20)
    height: implicitHeight
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 8
        Caption {
            text: win.menuItems[win.page][0]
            Layout.minimumWidth: 0
            font.pixelSize: bar.titleSize
            font.weight: Font.DemiBold
        }
        Item {
            Layout.fillWidth: true
        }
        Rectangle {
            id: tabStrip
            readonly property Item activeTab: tabRepeater.count > bar.current ? tabRepeater.itemAt(bar.current) : null
            visible: bar.tabs.length > 0
            radius: 18
            color: win.fill
            implicitHeight: bar.tabHeight + 4
            implicitWidth: tabRow.implicitWidth + 4
            Rectangle {
                x: 2 + (tabStrip.activeTab ? tabStrip.activeTab.x : 0)
                y: 2
                height: bar.tabHeight
                width: tabStrip.activeTab ? tabStrip.activeTab.width : 0
                radius: 16
                color: win.card
                Behavior on x {
                    enabled: !prefs.reduceMotion
                    NumberAnimation {
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on width {
                    enabled: !prefs.reduceMotion
                    NumberAnimation {
                        duration: 300
                        easing.type: Easing.OutCubic
                    }
                }
            }
            Row {
                id: tabRow
                x: 2
                y: 2
                Repeater {
                    id: tabRepeater
                    model: bar.tabs
                    ActionButton {
                        height: bar.tabHeight
                        text: modelData
                        background: Rectangle {
                            color: "transparent"
                            radius: 16
                            border.color: win.accent
                            border.width: parent.visualFocus ? 2 : 0
                        }
                        onClicked: bar.current = index
                        Keys.onLeftPressed: if (index > 0) {
                            bar.current--;
                            tabRepeater.itemAt(bar.current).forceActiveFocus();
                        }
                        Keys.onRightPressed: if (index + 1 < bar.tabs.length) {
                            bar.current++;
                            tabRepeater.itemAt(bar.current).forceActiveFocus();
                        }
                    }
                }
            }
        }
        Item {
            Layout.fillWidth: true
        }
        ActionButton {
            visible: bar.action !== ""
            text: bar.action
            primary: true
            enabled: bar.available
            onClicked: bar.triggered()
        }
    }
}
