import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: card
    property var g
    property var labels: []
    signal open(int section)
    function f(v) { return (v === undefined || v === null) ? "--" : v.toFixed(1) }
    radius: 12; color: "white"; border.width: 3
    border.color: g.level === "crit" ? "#d32f2f" : g.level === "warn" ? "#f9a825" : "#2e7d32"

    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 8
        RowLayout {
            Label { text: g.name + " · " + g.crop; font.pixelSize: 22; font.bold: true }
            Item { Layout.fillWidth: true }
            Label { text: g.msg; font.bold: true; color: card.border.color }
        }
        RowLayout {
            spacing: 24
            Label { text: f(g.tin) + " °C"; font.pixelSize: 44; font.bold: true }
            Label { text: "Humedad int. " + f(g.hin) + " %\nTemp. ext. " + f(g.tout) + " °C" }
            Label { text: "Suelo medio " + f(g.soil) + " %\nRadiación " + g.rad.toFixed(0) + " W/m²" }
            Label { text: "Riego " + (g.pump ? "ON" : "off") + " · Ventana " + (g.win ? "abierta" : "cerrada")
                          + "\nCalefacción " + (g.heat ? "ON" : "off") + " · Malla " + (g.shade ? "extendida" : "recogida") }
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: card.labels
                Button { text: modelData; Layout.fillWidth: true; Layout.preferredHeight: 52
                         onClicked: card.open(index) }
            }
        }
    }
}
