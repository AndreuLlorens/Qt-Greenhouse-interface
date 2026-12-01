import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 1100; height: 820; visible: true; title: "Invernaderos"; color: "#eef2ee"
    property int lang: 0
    property int selG: 0
    property int selS: 0
    property string now: Qt.formatTime(new Date(), "HH:mm:ss")
    readonly property var T: [
        ["Supervisión", "Control de dispositivos", "Alertas e incidencias", "Histórico y análisis", "Gestión de cultivos"],
        ["Supervisió", "Control de dispositius", "Alertes i incidències", "Històric i anàlisi", "Gestió de cultius"],
        ["Monitoring", "Device control", "Alerts & incidents", "History & analysis", "Crop management"]]
    Timer { interval: 1000; running: true; repeat: true; onTriggered: win.now = Qt.formatTime(new Date(), "HH:mm:ss") }

    header: ToolBar {
        RowLayout {
            anchors.fill: parent; anchors.margins: 8
            Label { text: "🕒 " + win.now; font.pixelSize: 20 }
            Item { Layout.fillWidth: true }
            ComboBox { model: ["ES", "VAL", "EN"]; onActivated: win.lang = currentIndex }
            Button { text: "⚙ Configuración" }
            Button { text: "👤 Usuario" }
        }
    }

    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 12
        Repeater {
            model: 3
            GreenhouseCard {
                Layout.fillWidth: true; Layout.fillHeight: true
                g: sim.greenhouses[index]; labels: win.T[win.lang]
                onOpen: (s) => { win.selG = index; win.selS = s; dlg.open() }
            }
        }
    }

    Dialog {
        id: dlg
        anchors.centerIn: parent; modal: true; width: 520; standardButtons: Dialog.Close
        property var g: sim.greenhouses[win.selG]
        title: win.T[win.lang][win.selS] + " – " + g.name
        function fmt(v) { return (v === undefined || v === null) ? "--" : v.toFixed(1) }
        function body() {
            switch (win.selS) {
            case 0: return "T int: " + fmt(g.tin) + " °C   T ext: " + fmt(g.tout) + " °C\nHum int: " + fmt(g.hin)
                    + " %   Hum ext: " + fmt(g.hout) + " %\nSuelo: " + fmt(g.soil) + " %   Radiación: " + g.rad.toFixed(0)
            case 1: return "Bomba: " + g.pump + "\nVálvula: " + g.valve + "\nVentana: " + g.win
                    + "\nCalefacción: " + g.heat + "\nMalla: " + g.shade
            case 2: return g.msg + "\n\nProvocar fallo (simulador):"
            default: return "Pantalla en desarrollo."
            }
        }
        ColumnLayout {
            Label { text: dlg.body() }
            Flow {
                visible: win.selS === 2; spacing: 6
                Repeater {
                    model: ["helada", "bomba", "sensor", "agua", "ninguno"]
                    Button { text: modelData; onClicked: sim.setFault(win.selG, modelData) }
                }
            }
        }
    }
}
