import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 1100; height: 820; visible: true; title: "Invernaderos"; color: "#eef2ee"
    property int lang: 0
    property string now: Qt.formatTime(new Date(), "HH:mm:ss")
    readonly property var pages: ["Supervision.qml", "Control.qml", "Avisos.qml", "Historial.qml", "Cultivos.qml"]
    readonly property var T: [
        ["Cómo está todo", "Manejar aparatos", "Avisos y problemas", "Historial y gráficas", "Mis cultivos"],
        ["Com està tot", "Manejar aparells", "Avisos i problemes", "Historial i gràfiques", "Els meus cultius"],
        ["How is everything", "Control devices", "Alerts & problems", "History & charts", "My crops"]]
    Timer { interval: 1000; running: true; repeat: true; onTriggered: win.now = Qt.formatTime(new Date(), "HH:mm:ss") }

    header: ToolBar {
        RowLayout {
            anchors.fill: parent; anchors.margins: 8
            Button { text: "← Volver"; visible: stack.depth > 1; onClicked: stack.pop() }
            Label { text: stack.depth > 1 ? stack.currentItem.title : "Mis invernaderos"; font.pixelSize: 20; font.bold: true }
            Item { Layout.fillWidth: true }
            Label { text: "🕒 " + win.now; font.pixelSize: 20 }
            ComboBox { model: ["ES", "VAL", "EN"]; onActivated: win.lang = currentIndex }
            Button { text: "⚙ Configuración" }
            Button { text: "👤 Usuario" }
        }
    }

    StackView { id: stack; anchors.fill: parent; initialItem: homeC }

    Component {
        id: homeC
        Item {
            ColumnLayout {
                anchors.fill: parent; anchors.margins: 12; spacing: 12
                Repeater {
                    model: 3
                    GreenhouseCard {
                        Layout.fillWidth: true; Layout.fillHeight: true
                        g: sim.greenhouses[index]; labels: win.T[win.lang]
                        onOpen: (s) => stack.push(Qt.resolvedUrl(win.pages[s]), { gi: index })
                    }
                }
            }
        }
    }

    AlarmPopup { crit: sim.alarms.filter(a => a.level === "crit" && a.state === "activa") }
}
