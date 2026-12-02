import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
// Aviso rojo a pantalla casi completa: solo para alarmas CRÍTICAS sin atender.
Popup {
    id: p
    property var crit: []
    readonly property var a: crit.length > 0 ? crit[0] : ({ actions: [] })
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: parent.width * 0.88; height: parent.height * 0.82
    modal: true; closePolicy: Popup.NoAutoClose
    onCritChanged: crit.length > 0 ? open() : close()
    background: Rectangle { color: "#b71c1c"; radius: 18; border.color: "white"; border.width: 4 }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 24; spacing: 10
        Label { text: "⚠ ALARMA CRÍTICA – " + (a.ghName || ""); color: "white"; font.pixelSize: 32; font.bold: true }
        Label { Layout.fillWidth: true; wrapMode: Text.Wrap; color: "white"; font.pixelSize: 26; text: a.cause || "" }
        Label { color: "white"; font.pixelSize: 18
                text: "📍 Dónde: " + (a.sector || "") + "\n🕒 Cuándo: " + (a.when || "") + "\n📌 Estado: " + (a.stateName || "") }
        Label { text: "Qué hacer ahora:"; color: "white"; font.pixelSize: 20; font.bold: true }
        Repeater { model: a.actions; Label { Layout.fillWidth: true; wrapMode: Text.Wrap; color: "white"; font.pixelSize: 20; text: "• " + modelData } }
        Item { Layout.fillHeight: true }
        Button { text: "✔ Entendido, me ocupo yo"; font.pixelSize: 22; Layout.fillWidth: true; Layout.preferredHeight: 70
                 onClicked: sim.acknowledge(a.id) }
    }
}
