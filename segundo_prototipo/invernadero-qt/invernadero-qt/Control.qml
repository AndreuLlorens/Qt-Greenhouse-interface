import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Page {
    property int gi
    property var g: sim.greenhouses[gi]
    title: "Manejar aparatos – Invernadero " + (gi + 1)
    readonly property var devs: [["pump", "💧 Riego (bomba y válvulas)"], ["win", "🪟 Ventanas del techo"],
                                 ["heat", "🔥 Calefacción"], ["shade", "⛱ Malla de sombreo"]]
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 12
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 70; radius: 10; color: g.auto ? "#e3f1e3" : "#fff3cd"
            RowLayout {
                anchors.fill: parent; anchors.margins: 12
                Label { Layout.fillWidth: true; wrapMode: Text.Wrap
                        text: g.auto ? "Modo automático: el sistema decide solo según la temperatura, el sol y la tierra."
                                     : "Modo manual: mandas tú. Acuérdate de volver a automático." }
                Button { text: g.auto ? "Pasar a manual" : "Volver a automático"; onClicked: sim.setAuto(gi, !g.auto) }
            }
        }
        Repeater {
            model: devs
            RowLayout {
                Layout.fillWidth: true
                Label { text: modelData[1]; font.pixelSize: 20; Layout.fillWidth: true }
                Label { text: g[modelData[0]] ? "ENCENDIDO" : "apagado"; font.bold: true; Layout.preferredWidth: 120 }
                Button { text: g[modelData[0]] ? "Apagar" : "Encender"; Layout.preferredHeight: 52
                         onClicked: sim.setDevice(gi, modelData[0], !g[modelData[0]]) }
            }
        }
        Label { text: "Si tocas un aparato, el invernadero pasa a modo manual."; color: "#666" }
        Item { Layout.fillHeight: true }
    }
}
