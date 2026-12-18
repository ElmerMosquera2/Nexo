pragma Singleton
import QtQuick

QtObject {
    id: theme

    // ─────────────────────── Preferencias de tema ───────────────────────
    // 0 = seguir al sistema, 1 = claro, 2 = oscuro
    property int preferenciaTema: 0
    readonly property bool sistemaClaro: Application.styleHints.colorScheme !== Qt.Dark
    readonly property bool lightMode: preferenciaTema === 0 ? sistemaClaro : preferenciaTema === 1

    // ─────────────────────── Accesibilidad y personalización (dominio-4) ───────────────────────
    property bool reducirTransparencia: false
    property bool reducirMovimiento: false
    property real escalaFuente: 1.0          // 0.85 (11 px) .. 1.65 (21 px); 1.39 = 18 px accesible
    property real nivelTransparencia: 0.72   // 0.0 (opaco) .. 1.0 (máxima transparencia)

    // Tokens reactivos de tamaño de fuente (garantizan notificación QML/AOT en todas las vistas)
    readonly property int fs11: Math.max(11, Math.round(11 * escalaFuente))
    readonly property int fs12: Math.max(11, Math.round(12 * escalaFuente))
    readonly property int fs13: Math.max(11, Math.round(13 * escalaFuente))
    readonly property int fs15: Math.max(11, Math.round(15 * escalaFuente))
    readonly property int fs16: Math.max(11, Math.round(16 * escalaFuente))
    readonly property int fs17: Math.max(11, Math.round(17 * escalaFuente))
    readonly property int fs20: Math.max(11, Math.round(20 * escalaFuente))
    readonly property int fs22: Math.max(11, Math.round(22 * escalaFuente))
    readonly property int fs26: Math.max(11, Math.round(26 * escalaFuente))
    readonly property int fuenteBasePx: fs13

    // ─────────────────────── Presets de acento (sección 2.2) ───────────────────────
    // 0 = Azul, 1 = Verde, 2 = Naranja, 3 = Rosa, 4 = Violeta
    property int presetAcento: 0
    readonly property var presetsAcento: [
        { id: 0, nombre: qsTr("Azul"), color: "#007aff" },
        { id: 1, nombre: qsTr("Verde"), color: "#30a46c" },
        { id: 2, nombre: qsTr("Naranja"), color: "#ff9500" },
        { id: 3, nombre: qsTr("Rosa"), color: "#ff2d55" },
        { id: 4, nombre: qsTr("Violeta"), color: "#af52de" }
    ]

    readonly property color accentBase: {
        const idx = Math.max(0, Math.min(presetAcento, presetsAcento.length - 1))
        return presetsAcento[idx].color
    }

    // ─────────────────────── Neutros y superficies (sección 2.1) ───────────────────────
    property color bg: lightMode ? "#f2f2f7" : "#1c1c1e"
    property color card: lightMode ? "#ffffff" : "#2c2c2e"
    property color lab: lightMode ? "#1c1c1e" : "#ffffff"
    property color lab2: lightMode ? "#6c6c70" : "#aeaeb2"
    property color sep: lightMode ? Qt.rgba(60 / 255, 60 / 255, 67 / 255, 0.16)
                                  : Qt.rgba(1, 1, 1, 0.16)
    property color fill: lightMode ? Qt.rgba(120 / 255, 120 / 255, 128 / 255, 0.14)
                                   : Qt.rgba(120 / 255, 120 / 255, 128 / 255, 0.32)
    property color solid: lightMode ? "#f7f7fa" : "#2a2a2d"

    // ─────────────────────── Acento derivado (sección 2.2) ───────────────────────
    property color accent: lightMode ? accentBase : Qt.lighter(accentBase, 1.14)
    readonly property color selectionBg: Qt.alpha(accent, 0.16)
    readonly property color badgeAccentBg: Qt.alpha(accent, 0.18)
    readonly property color accentText: "#ffffff"

    // ─────────────────────── Estados (sección 2.3) ───────────────────────
    readonly property color successBg: Qt.rgba(36 / 255, 138 / 255, 61 / 255, 0.15)
    property color successText: lightMode ? "#248a3d" : "#30d158"

    readonly property color warningBg: Qt.rgba(1, 159 / 255, 10 / 255, 0.20)
    property color warningText: lightMode ? "#a05a00" : "#ffb340"

    readonly property color errorBg: Qt.rgba(1, 59 / 255, 48 / 255, 0.16)
    readonly property color errorBadgeBg: Qt.rgba(1, 59 / 255, 48 / 255, 0.20)
    property color errorText: lightMode ? "#c9261c" : "#ff6961"

    // ─────────────────────── Material de vidrio (sección 5.1 + dominio-4) ───────────────────────
    // A mayor nivelTransparencia, menor opacidad del tinte (más translúcido)
    readonly property real glassAlphaClaro: Math.max(0.28, Math.min(0.95, 0.94 - (nivelTransparencia * 0.58)))
    readonly property real glassAlphaOscuro: Math.max(0.26, Math.min(0.95, 0.94 - (nivelTransparencia * 0.61)))
    property color glassTint: lightMode ? Qt.rgba(1, 1, 1, glassAlphaClaro)
                                        : Qt.rgba(44 / 255, 44 / 255, 48 / 255, glassAlphaOscuro)
    property color glassHighlight: lightMode ? Qt.rgba(1, 1, 1, 0.60)
                                             : Qt.rgba(1, 1, 1, 0.14)
    property color glassShadow: lightMode ? Qt.rgba(0, 0, 0, 0.12)
                                          : Qt.rgba(0, 0, 0, 0.50)
    property color glassRim0: lightMode ? Qt.rgba(1, 1, 1, 0.95)
                                        : Qt.rgba(1, 1, 1, 0.40)
    property color glassRimMid: lightMode ? Qt.rgba(1, 1, 1, 0.12)
                                          : Qt.rgba(1, 1, 1, 0.04)
    property color glassRim1: lightMode ? Qt.rgba(1, 1, 1, 0.70)
                                        : Qt.rgba(1, 1, 1, 0.28)

    // ─────────────────────── Forma y espacio (sección 4 + contenedores adaptativos) ───────────────────────
    readonly property int radiusWindow: 16
    readonly property int radiusPalette: 20
    readonly property int topBarHeight: Math.max(48, Math.round(fs13 * 2.4 + 16))
    readonly property int radiusTopBar: Math.round(topBarHeight / 2)
    readonly property int radiusCard: 12
    readonly property int radiusNavRow: 10
    readonly property int radiusPill: 99
    readonly property int colSpacing: 14
    readonly property int contentTopMargin: topBarHeight + 28

    // ─────────────────────── Movimiento (sección 7) ───────────────────────
    readonly property int animFast: reducirMovimiento ? 0 : 150
    readonly property int animSpring: reducirMovimiento ? 0 : 300
    readonly property int animTheme: reducirMovimiento ? 0 : 200

    // Transiciones suaves al cambiar de tema (lineal 200 ms, desactivadas con Reducir movimiento)
    Behavior on bg { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on card { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on lab { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on lab2 { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on sep { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on fill { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on solid { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on accent { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on successText { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on warningText { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on errorText { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on glassTint { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }
    Behavior on glassHighlight { enabled: !theme.reducirMovimiento; ColorAnimation { duration: theme.animTheme; easing.type: Easing.Linear } }

    // ─────────────────────── Helpers ───────────────────────
    // Escala de fuente global respetando el mínimo legible de 11 px (dominio-2 y dominio-4)
    function fs(px) {
        return Math.max(11, Math.round(px * escalaFuente))
    }

    function alternarTema() {
        preferenciaTema = lightMode ? 2 : 1
    }

    function seleccionarAcento(indice) {
        if (indice >= 0 && indice < presetsAcento.length) {
            presetAcento = indice
        }
    }

    function nombreAcentoActual() {
        const idx = Math.max(0, Math.min(presetAcento, presetsAcento.length - 1))
        return presetsAcento[idx].nombre
    }

    // Moneda: pesos colombianos, formato es-CO sin decimales (sección 6)
    function formatoCOP(valor) {
        const n = Math.round(Number(valor) || 0)
        const negativo = n < 0
        const absStr = Math.abs(n).toString()
        const formateado = absStr.replace(/\B(?=(\d{3})+(?!\d))/g, ".")
        return (negativo ? "-$" : "$") + formateado
    }
}
