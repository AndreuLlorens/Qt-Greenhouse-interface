import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Rectangle {
    id: card
    property var g
    property var labels: []
    signal open(int section)
    function f(v) { return (v === undefined || v === null) ? "--" : v.toFixed(1) }
    radius: 12; color: "white"; border.width: 3; border.color: sim.color(g.level)
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 8
        RowLayout {
            Label { text: g.name + " · " + g.crop; font.pixelSize: 22; font.bold: true; color: "#1b261b" }
            Item { Layout.fillWidth: true }
            Label { text: g.msg; font.bold: true; color: card.border.color }
        }
        RowLayout {
            spacing: 24
            Label { text: f(g.tin) + " °C"; font.pixelSize: 44; font.bold: true; color: "#1b261b" }
            Label { color: "#1b261b"; text: "Humedad dentro " + f(g.hin) + " %\nFuera hace " + f(g.tout) + " °C" }
            Label { color: "#1b261b"; text: "Tierra " + f(g.soil) + " %\nSol " + g.rad.toFixed(0) + " W/m²" }
            Label { color: "#1b261b"; text: "Riego " + (g.pump ? "regando" : "parado") + " · Ventanas " + (g.win ? "abiertas" : "cerradas")
                    + "\nCalefacción " + (g.heat ? "encendida" : "apagada") + " · Malla " + (g.shade ? "extendida" : "recogida") }
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: card.labels
                Button { text: modelData; Layout.fillWidth: true; Layout.preferredHeight: 52; onClicked: card.open(index) }
            }
        }
    }
}
