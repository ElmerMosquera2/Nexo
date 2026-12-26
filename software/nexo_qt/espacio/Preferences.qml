import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import QtCore

ColumnLayout {
    id: configuration
    spacing: 16

    Settings {
        id: business
        category: "Negocio"
        property string name
        property string nit
        property string address
        property string phone
        property string email
    }

    readonly property var names: ["Azul", "Verde", "Naranja", "Rosa", "Violeta"]
    readonly property bool registered: !!(business.name || business.nit || business.address || business.phone || business.email)

    component Copy: Caption {
        Layout.fillWidth: true
        font.pixelSize: muted ? win.detailSize : win.navigationSize
        wrapMode: Text.Wrap
        elide: Text.ElideNone
    }

    component Setting: GridLayout {
        id: setting
        property string title
        property string hint
        Layout.fillWidth: true
        Layout.margins: 17
        columns: width < 430 + win.growth * 6 ? 1 : 2
        columnSpacing: 28
        rowSpacing: 12
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            Copy {
                text: setting.title
            }
            Copy {
                text: setting.hint
                muted: true
            }
        }
    }

    component Separator: Rectangle {
        Layout.fillWidth: true
        Layout.leftMargin: 18
        implicitHeight: 1
        color: win.fill
    }

    component Selector: ComboBox {
        id: choice
        Layout.preferredWidth: Math.min(settingsList.width - 36, 190 + win.growth * 3)
        implicitHeight: Math.max(36, selectionText.implicitHeight + 16)
        contentItem: Caption {
            id: selectionText
            text: choice.displayText
            font.pixelSize: win.controlSize + 1
            wrapMode: Text.Wrap
            elide: Text.ElideNone
            verticalAlignment: Text.AlignVCenter
        }
        font.pixelSize: win.controlSize + 1
        palette.buttonText: win.ink
        palette.window: win.card
        palette.base: win.card
        palette.text: win.ink
        background: Rectangle {
            radius: 10
            color: win.fill
            border.color: win.accent
            border.width: choice.visualFocus ? 2 : 0
        }
        delegate: ItemDelegate {
            width: choice.width
            text: modelData
            contentItem: Caption {
                text: modelData
                font.pixelSize: win.controlSize + 1
                wrapMode: Text.Wrap
                elide: Text.ElideNone
            }
            font.pixelSize: win.controlSize + 1
            highlighted: choice.highlightedIndex === index
        }
        onActivated: win.tell("Preferencia guardada.")
    }

    Toolbar {
        titleSize: Math.min(win.headingSize, Math.floor((width - 36) / 7.5))
        Layout.fillWidth: true
    }
    Flickable {
        id: settingsList
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        contentWidth: width
        contentHeight: groups.implicitHeight + 24
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}
        ColumnLayout {
            id: groups
            width: parent.width
            spacing: 10
            Copy {
                text: "Personalización"
                font.pixelSize: win.headingSize + 2
                font.weight: Font.DemiBold
            }
            Card {
                Layout.fillWidth: true
                implicitHeight: options.implicitHeight
                ColumnLayout {
                    id: options
                    width: parent.width
                    spacing: 0
                    Setting {
                        title: "Modo de apariencia"
                        hint: "Selecciona el tema visual de la aplicación."
                        Rectangle {
                            color: win.fill
                            radius: height / 2
                            implicitWidth: modes.implicitWidth + 6
                            implicitHeight: modes.implicitHeight + 6
                            Grid {
                                id: modes
                                columns: settingsList.width < 160 + win.growth * 4 + 40 ? 1 : 2
                                anchors.centerIn: parent
                                Repeater {
                                    model: ["Claro", "Oscuro"]
                                    ActionButton {
                                        text: modelData
                                        textSize: win.controlSize
                                        selected: prefs.dark === (index === 1)
                                        Accessible.checkable: true
                                        Accessible.checked: selected
                                        background: Rectangle {
                                            radius: height / 2
                                            color: parent.selected ? win.card : "transparent"
                                            border.color: win.accent
                                            border.width: parent.visualFocus ? 2 : 0
                                        }
                                        onClicked: {
                                            prefs.dark = index === 1;
                                            win.tell("Preferencia guardada.");
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Separator {}
                    Setting {
                        title: "Color de acento"
                        hint: "Define el color de las acciones y los estados de selección."
                        ColumnLayout {
                            Row {
                                spacing: 8
                                Repeater {
                                    model: configuration.names
                                    Button {
                                        id: swatch
                                        width: 34
                                        height: 34
                                        text: modelData
                                        Accessible.checkable: true
                                        Accessible.checked: prefs.tint === index
                                        ToolTip.visible: hovered
                                        ToolTip.text: modelData
                                        contentItem: Item {}
                                        background: Rectangle {
                                            radius: 17
                                            color: "transparent"
                                            border.color: swatch.visualFocus ? win.ink : win.accent
                                            border.width: prefs.tint === index || swatch.visualFocus ? 2 : 0
                                            Rectangle {
                                                anchors.fill: parent
                                                anchors.margins: 4
                                                color: win.colors[index]
                                                radius: 13
                                            }
                                        }
                                        onClicked: {
                                            prefs.tint = index;
                                            win.tell("Preferencia guardada.");
                                        }
                                    }
                                }
                            }
                            Copy {
                                text: configuration.names[prefs.tint]
                                muted: true
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                    Separator {}
                    Setting {
                        title: "Transparencia"
                        hint: "Ajusta la intensidad del vidrio en las superficies funcionales."
                        Selector {
                            objectName: "transparency"
                            Accessible.name: "Transparencia"
                            model: ["0 % — Sólido", "25 %", "50 %", "75 %", "100 % — Máxima"]
                            currentIndex: prefs.transparency / 25
                            onActivated: index => prefs.transparency = index * 25
                        }
                    }
                    Separator {}
                    Setting {
                        title: "Escala de fuente"
                        hint: "Ajusta el tamaño del texto respecto a la escala base."
                        Selector {
                            id: scaleChoice
                            objectName: "fontScale"
                            Accessible.name: "Escala de fuente"
                            model: ["x1 — Base", "x1.25", "x1.5", "x1.75", "x2", "x2.25", "x2.5", "x2.75", "x3 — Máxima"]
                            currentIndex: prefs.zoomIndex
                            onActivated: index => {
                                prefs.zoomIndex = index;
                                Qt.callLater(function () {
                                    let y = scaleChoice.mapToItem(groups, 0, 0).y;
                                    settingsList.contentY = Math.max(0, y + scaleChoice.height - settingsList.height + 24);
                                });
                            }
                        }
                    }
                }
            }
            Copy {
                Layout.topMargin: 16
                text: "Negocio"
                font.pixelSize: win.headingSize + 2
                font.weight: Font.DemiBold
            }
            Card {
                Layout.fillWidth: true
                implicitHeight: details.implicitHeight + 34
                GridLayout {
                    id: details
                    width: parent.width - 36
                    anchors.centerIn: parent
                    columns: width < 430 + win.growth * 6 ? 1 : 2
                    rowSpacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true
                        Copy {
                            text: "Información del negocio"
                        }
                        Copy {
                            muted: true
                            text: business.name || (configuration.registered ? "Información registrada." : "Sin información registrada.")
                        }
                        Repeater {
                            model: [["NIT", business.nit], ["Dirección", business.address], ["Teléfono", business.phone], ["Correo", business.email]]
                            Copy {
                                visible: !!modelData[1]
                                muted: true
                                text: modelData[0] + ": " + modelData[1]
                            }
                        }
                    }
                    ActionButton {
                        id: edit
                        Layout.maximumWidth: details.width
                        multiline: true
                        text: configuration.registered ? "Editar información" : "Configurar"
                        textSize: win.controlSize
                        primary: true
                        onClicked: editor.open()
                    }
                }
            }
        }
    }

    component Input: ColumnLayout {
        property alias field: input
        property alias label: input.placeholderText
        property alias limit: input.maximumLength
        Layout.fillWidth: true
        Copy {
            text: input.placeholderText
        }
        Field {
            id: input
            Layout.fillWidth: true
            font.pixelSize: win.controlSize + 1
            implicitHeight: win.controlSize + 24
            onActiveFocusChanged: if (activeFocus) {
                let y = mapToItem(fields, 0, 0).y;
                if (y + height > form.contentY + form.height)
                    form.contentY = y + height - form.height;
                else if (y < form.contentY)
                    form.contentY = Math.max(0, y - height);
            }
        }
    }

    Panel {
        id: editor
        width: Math.min(win.width - 32, 560 + win.growth * 4)
        height: Math.min(win.height - 32, dialog.implicitHeight + 40)
        onAboutToShow: {
            win.dismissNotice();
            nameField.field.text = business.name;
            nitField.field.text = business.nit;
            addressField.field.text = business.address;
            phoneField.field.text = business.phone;
            emailField.field.text = business.email;
            form.contentY = 0;
        }
        onOpened: nameField.field.forceActiveFocus()
        onClosed: edit.forceActiveFocus()
        ColumnLayout {
            id: dialog
            anchors.fill: parent
            spacing: 16
            Flickable {
                id: form
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: fields.implicitHeight
                contentHeight: fields.implicitHeight
                clip: true
                ScrollBar.vertical: ScrollBar {}
                ColumnLayout {
                    id: fields
                    width: parent.width
                    spacing: 12
                    Copy {
                        text: "Información del negocio"
                        font.pixelSize: win.headingSize + 4
                        font.weight: Font.DemiBold
                    }
                    Separator {}
                    Input {
                        id: nameField
                        label: "Nombre comercial"
                        limit: 120
                    }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: width >= 470 + win.growth * 6 ? 2 : 1
                        columnSpacing: 16
                        Input {
                            id: nitField
                            label: "NIT"
                            limit: 30
                        }
                        Input {
                            id: phoneField
                            label: "Teléfono"
                            limit: 40
                        }
                    }
                    Input {
                        id: addressField
                        label: "Dirección"
                        limit: 180
                    }
                    Input {
                        id: emailField
                        label: "Correo electrónico"
                        limit: 160
                    }
                }
            }
            Separator {}
            RowLayout {
                Layout.alignment: Qt.AlignRight
                ActionButton {
                    text: "Cancelar"
                    textSize: win.controlSize
                    onClicked: editor.close()
                }
                ActionButton {
                    text: "Guardar"
                    textSize: win.controlSize
                    primary: true
                    onClicked: {
                        let email = emailField.field.text.trim();
                        if (email && !/^[^\s@]+@[^\s@]+$/.test(email)) {
                            emailField.field.forceActiveFocus();
                            win.tell("Revisa el correo electrónico.", true);
                            return;
                        }
                        business.name = nameField.field.text.trim();
                        business.nit = nitField.field.text.trim();
                        business.phone = phoneField.field.text.trim();
                        business.address = addressField.field.text.trim();
                        business.email = email;
                        editor.close();
                        win.tell("Información del negocio guardada.");
                    }
                }
            }
        }
    }
}
