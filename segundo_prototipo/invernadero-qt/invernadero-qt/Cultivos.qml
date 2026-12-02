import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Page {
    property int gi
    property var g: sim.greenhouses[gi]
    title: "Mis cultivos – Invernadero " + (gi + 1)
    readonly property var R: ({ "Tomate": { t: [18, 26], h: [60, 80], s: [55, 80] },
                                "Pimiento": { t: [20, 28], h: [60, 75], s: [55, 75] } })
    property var r: R[g.crop]
    function est(v, a) { return (v === undefined || v === null) ? "Sin datos" : v < a[0] ? "Demasiado bajo ⚠" : v > a[1] ? "Demasiado alto ⚠" : "Bien ✔" }
    function row(n, a, v, u) { return [n, a[0] + " – " + a[1] + " " + u, (v === undefined || v === null) ? "--" : v.toFixed(1) + " " + u, est(v, a)] }
    property var rows: [row("Temperatura", r.t, g.tin, "°C"), row("Humedad del aire", r.h, g.hin, "%"), row("Humedad de la tierra", r.s, g.soil, "%")]
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 10
        Label { text: "🍅 " + g.crop; font.pixelSize: 28; font.bold: true }
        GridLayout {
            columns: 4; columnSpacing: 20; rowSpacing: 10
            Label { text: "Qué mido"; font.bold: true } Label { text: "Lo ideal"; font.bold: true }
            Label { text: "Ahora"; font.bold: true } Label { text: "¿Cómo va?"; font.bold: true }
            Repeater { model: rows.reduce((a, b) => a.concat(b), []); Label { text: modelData } }
        }
        Label { text: "Valores orientativos. Ajústalos con tu técnico según la variedad y la fase del cultivo."; color: "#666" }
        Item { Layout.fillHeight: true }
    }
}
