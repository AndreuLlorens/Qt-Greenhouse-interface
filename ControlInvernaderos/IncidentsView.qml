import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: incRoot
    implicitHeight: incCol.implicitHeight
    height: incCol.implicitHeight

    ColumnLayout {
        id: incCol
        width: parent.width
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            radius: 12
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Column {
                    Layout.fillWidth: true
                    Text { text: rootWindow.tr("incidentsTitle"); color: "#0F172A"; font.pixelSize: 15; font.bold: true }
                    Text { text: rootWindow.tr("diagnostics"); color: "#64748B"; font.pixelSize: 11 }
                }

                Rectangle {
                    height: 30; width: expIncTxt.implicitWidth + 20; radius: 9
                    color: "#047857"
                    Text { id: expIncTxt; anchors.centerIn: parent; text: rootWindow.tr("exportCsvShort"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.exportErrorsCSV() }
                }

                Rectangle {
                    height: 30; width: backIncTxt.implicitWidth + 18; radius: 9
                    color: "#F1F5F9"
                    Text { id: backIncTxt; anchors.centerIn: parent; text: rootWindow.tr("backHome"); color: "#1E293B"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.navigateTo("nexo") }
                }
            }
        }

        // Tabla de Incidencias
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: tableCol.implicitHeight
            radius: 12
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"
            clip: true

            ColumnLayout {
                id: tableCol
                width: parent.width
                spacing: 0

                // Cabecera de tabla
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    color: "#F1F5F9"
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 10
                        Text { text: rootWindow.tr("colTime"); color: "#334155"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 70 }
                        Text { text: rootWindow.tr("colCode"); color: "#334155"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 85 }
                        Text { text: rootWindow.tr("colReasonCause"); color: "#334155"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true; Layout.preferredWidth: 320 }
                        Text { text: rootWindow.tr("colSeverity"); color: "#334155"; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 85 }
                        Text { text: rootWindow.tr("colRecommendations"); color: "#334155"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true; Layout.preferredWidth: 260 }
                    }
                }

                Repeater {
                    model: Math.min(8, gcs.incidents.length)
                    delegate: Rectangle {
                        property var inc: gcs.incidents[index]
                        property bool isCrit: inc.severity === "Crítica"
                        property bool isWarn: inc.severity === "Alerta" || inc.severity === "Alta" || inc.severity === "Media"

                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.max(46, rowContent.implicitHeight + 12)
                        color: "#FFFFFF"

                        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: "#F1F5F9" }

                        RowLayout {
                            id: rowContent
                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 10

                            Text {
                                text: inc.time
                                color: "#1E293B"; font.pixelSize: 11; font.bold: true; font.family: "Consolas"
                                Layout.preferredWidth: 70
                            }

                            Item {
                                Layout.preferredWidth: 85; Layout.preferredHeight: 22
                                Rectangle {
                                    height: 20; width: codeBadgeTxt.implicitWidth + 12; radius: 5
                                    color: "#0F172A"
                                    Text { id: codeBadgeTxt; anchors.centerIn: parent; text: inc.code || "ERR-GEN"; color: "#FCD34D"; font.pixelSize: 10; font.bold: true; font.family: "Consolas" }
                                }
                            }

                            Column {
                                Layout.fillWidth: true; Layout.preferredWidth: 320
                                Text {
                                    text: rootWindow.tr(inc.ghName) + " (" + rootWindow.tr(inc.sectorName) + ") — " + inc.reason
                                    color: "#0F172A"; font.pixelSize: 11; font.bold: true
                                    wrapMode: Text.WordWrap; width: parent.width
                                }
                                Text {
                                    text: rootWindow.tr("causePrefix") + " " + (inc.rootCause || rootWindow.tr("defaultCause"))
                                    color: "#475569"; font.pixelSize: 10
                                    wrapMode: Text.WordWrap; width: parent.width
                                }
                            }

                            Item {
                                Layout.preferredWidth: 85; Layout.preferredHeight: 22
                                Rectangle {
                                    height: 20; width: sevTxt.implicitWidth + 14; radius: 10
                                    color: isCrit ? "#DC2626" : (isWarn ? "#FBBF24" : "#F1F5F9")
                                    Text { id: sevTxt; anchors.centerIn: parent; text: rootWindow.tr(inc.severity); color: isCrit ? "#FFFFFF" : "#0F172A"; font.pixelSize: 10; font.bold: true }
                                }
                            }

                            Text {
                                text: inc.recommendation
                                color: "#334155"; font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true; Layout.preferredWidth: 260
                            }
                        }
                    }
                }
            }
        }
    }
}