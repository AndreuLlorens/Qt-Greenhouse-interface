import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Page {
    property int gi
    property var g: sim.greenhouses[gi]
    title: "Cómo está el Invernadero " + (gi + 1)
    function f(v, u) { return (v === undefined || v === null) ? "Sin datos" : v.toFixed(1) + " " + u }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 10
        GridLayout {
            columns: 3; Layout.fillWidth: true; columnSpacing: 10; rowSpacing: 10
            Tile { title: "Temperatura dentro"; value: f(g.tin, "°C"); hint: g.tin === undefined ? "Revisa el sensor" : "" }
            Tile { title: "Temperatura fuera"; value: f(g.tout, "°C") }
            Tile { title: "Sol (radiación)"; value: g.rad.toFixed(0) + " W/m²" }
            Tile { title: "Humedad del aire dentro"; value: f(g.hin, "%") }
            Tile { title: "Humedad del aire fuera"; value: f(g.hout, "%") }
            Tile { title: "Cultivo"; value: g.crop }
        }
        Label { text: "Humedad de la tierra por sector"; font.bold: true; font.pixelSize: 18 }
        Repeater {
            model: g.soils
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Sector " + (index + 1); Layout.preferredWidth: 90 }
                ProgressBar { from: 0; to: 100; value: modelData; Layout.fillWidth: true }
                Label { text: modelData.toFixed(0) + " %" + (modelData < 45 ? "  (seca)" : "") }
            }
        }
        Label { text: "Aparatos ahora: riego " + (g.pump ? "regando" : "parado") + " · ventanas " + (g.win ? "abiertas" : "cerradas")
                      + " · calefacción " + (g.heat ? "encendida" : "apagada") + " · malla " + (g.shade ? "extendida" : "recogida") }
        Item { Layout.fillHeight: true }
    }
}
