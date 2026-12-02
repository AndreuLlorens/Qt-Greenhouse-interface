import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Page {
    property int gi
    property var mine: sim.alarms.filter(a => a.gh === gi)
    title: "Avisos y problemas – Invernadero " + (gi + 1)
    ScrollView {
        id: sv; anchors.fill: parent; anchors.margins: 12; contentWidth: availableWidth
        ColumnLayout {
            width: sv.availableWidth; spacing: 10
            Label { visible: mine.length === 0; text: "✔ No hay avisos. Todo funciona con normalidad."; font.pixelSize: 20 }
            Repeater {
                model: mine
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: col.implicitHeight + 24
                    radius: 10; color: "white"; border.width: 3; border.color: sim.color(modelData.level)
                    ColumnLayout {
                        id: col; anchors.fill: parent; anchors.margins: 12
                        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; font.bold: true; font.pixelSize: 20
                                color: sim.color(modelData.level)
                                text: modelData.levelName.toUpperCase() + " · " + modelData.cause }
                        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; color: "#1b261b"
                                text: "📍 Dónde: " + modelData.sector + "\n🕒 Cuándo: " + modelData.when + "\n📌 Estado: " + modelData.stateName }
                        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; color: "#1b261b"
                                text: "Qué hacer:\n• " + modelData.actions.join("\n• ") }
                        Button { visible: modelData.state === "activa"; text: "✔ Reconocer aviso"
                                 onClicked: sim.acknowledge(modelData.id) }
                    }
                }
            }
            Label { text: "Probar fallos (simulador)"; font.bold: true; topPadding: 12 }
            Flow {
                Layout.fillWidth: true; spacing: 8
                Repeater {
                    model: [["helada", "Helada"], ["bomba", "Bomba averiada"], ["sensor", "Sensor sin datos"],
                            ["agua", "Corte de agua"], ["ninguno", "Quitar fallo"]]
                    Button { text: modelData[1]; onClicked: sim.setFault(gi, modelData[0]) }
                }
            }
        }
    }
}
