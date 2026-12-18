import QtQuick

Rectangle {
    id: chip

    property string text: ""
    // "neutral" | "success" | "warning" | "error" | "accent"
    property string tone: "neutral"

    implicitWidth: label.implicitWidth + 18
    implicitHeight: Math.max(22, label.implicitHeight + 4)
    radius: height / 2

    color: {
        if (tone === "success") return Theme.successBg
        if (tone === "warning") return Theme.warningBg
        if (tone === "error") return Theme.errorBg
        if (tone === "accent") return Theme.selectionBg
        return Theme.fill
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: chip.text
        font.pixelSize: Theme.fs(12)
        font.weight: Font.Medium
        font.features: ({ "tnum": 1 })
        color: {
            if (chip.tone === "success") return Theme.successText
            if (chip.tone === "warning") return Theme.warningText
            if (chip.tone === "error") return Theme.errorText
            if (chip.tone === "accent") return Theme.accent
            return Theme.lab2
        }
    }
}
