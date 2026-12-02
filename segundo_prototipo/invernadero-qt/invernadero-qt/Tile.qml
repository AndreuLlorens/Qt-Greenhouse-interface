import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Rectangle {
    property string title
    property string value
    property string hint: ""
    radius: 10; color: "white"; border.color: "#cfd8cf"
    Layout.fillWidth: true; Layout.preferredHeight: 110
    ColumnLayout {
        anchors.centerIn: parent
        Label { text: title; color: "#555" }
        Label { text: value; font.pixelSize: 30; font.bold: true; color: "#1b261b" }
        Label { text: hint; color: "#777"; visible: hint !== "" }
    }
}
