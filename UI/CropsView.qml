import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: cropsRoot
    implicitHeight: cropsCol.implicitHeight
    height: cropsCol.implicitHeight

    ColumnLayout {
        id: cropsCol
        width: parent.width
        spacing: 10

        // Cabecera
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            radius: 12
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 8

                Column {
                    Layout.fillWidth: true
                    Text { text: rootWindow.tr("cropsTitle"); color: "#0F172A"; font.pixelSize: 15; font.bold: true }
                }

                Rectangle {
                    height: 30; width: newPfTxt.implicitWidth + 18; radius: 9
                    color: "#047857"
                    Text { id: newPfTxt; anchors.centerIn: parent; text: rootWindow.tr("newProfile"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            rootWindow.editingProfile = null
                            rootWindow.profileModalOpen = true
                        }
                    }
                }

                Rectangle {
                    height: 30; width: newHvTxt.implicitWidth + 18; radius: 9
                    color: "#1E293B"
                    Text { id: newHvTxt; anchors.centerIn: parent; text: rootWindow.tr("newHarvest"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: {rootWindow.harvestModalOpen = true
                        rootWindow.editingHarvest = null
                        }
                    }
                }

                Rectangle {
                    height: 30; width: backCrTxt.implicitWidth + 18; radius: 9
                    color: "#F1F5F9"
                    Text { id: backCrTxt; anchors.centerIn: parent; text: rootWindow.tr("backHome"); color: "#1E293B"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.navigateTo("nexo") }
                }
            }
        }

        // Tarjetas de Perfiles de Cultivo
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Repeater {
                model: gcs.cropProfiles
                delegate: Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: pfCardCol.implicitHeight + 20
                    radius: 12
                    color: "#FFFFFF"
                    border.width: gcs.highContrast ? 2 : 1
                    border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

                    ColumnLayout {
                        id: pfCardCol
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                        anchors.margins: 10; spacing: 5

                        RowLayout {
                            Layout.fillWidth: true
                            Text { text: modelData.name; color: "#0F172A"; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                            // Botón Editar: SÓLIDO y protagonista (verde intenso + icono blanco)
                            Rectangle {
                                width: 24; height: 24; radius: 6
                                color: editPfMouse.containsMouse ? "#047857" : "#059669"

                                Text {
                                    anchors.centerIn: parent
                                    text: "✎"
                                    color: "#FFFFFF"
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                MouseArea {
                                    id: editPfMouse   // <--- Asegúrate de que esta línea está
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        rootWindow.editingProfile = modelData
                                        rootWindow.profileModalOpen = true
                                    }
                                }
                            }

                            // Botón Eliminar: DISCRETO (borde gris suave, solo se pone rojo al pasar el ratón)
                            Rectangle {
                                width: 24; height: 24; radius: 6
                                color: delPfMouse.containsMouse ? "#FEE2E2" : "transparent"
                                border.width: delPfMouse.containsMouse ? 0 : 1
                                border.color: "#E2E8F0"

                                Text {
                                    anchors.centerIn: parent
                                    text: "✕"
                                    color: delPfMouse.containsMouse ? "#B91C1C" : "#94A3B8"
                                    font.pixelSize: 11
                                    font.bold: true
                                }

                                MouseArea {
                                    id: delPfMouse    // <--- Asegúrate de que esta línea está
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: gcs.deleteCropProfile(modelData.id)
                                }
                            }
                        }
                        Text {
                            text: modelData.agro
                            color: "#475569"; font.pixelSize: 10
                            wrapMode: Text.WordWrap; Layout.fillWidth: true
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: "#F1F5F9" }

                        RowLayout { Layout.fillWidth: true; Text { text: rootWindow.tr("frostMin"); color: "#334155"; font.pixelSize: 10; Layout.fillWidth: true } Text { text: gcs.fmtTemp(modelData.frost) + " / " + gcs.fmtTemp(modelData.tmin); font.pixelSize: 10; font.bold: true; color: "#0F172A" } }
                        RowLayout { Layout.fillWidth: true; Text { text: rootWindow.tr("optimalColon"); color: "#334155"; font.pixelSize: 10; Layout.fillWidth: true } Text { text: gcs.fmtTemp(modelData.toptmin) + " — " + gcs.fmtTemp(modelData.toptmax); font.pixelSize: 10; font.bold: true; color: "#0F172A" } }
                        RowLayout { Layout.fillWidth: true; Text { text: rootWindow.tr("maxRad"); color: "#334155"; font.pixelSize: 10; Layout.fillWidth: true } Text { text: gcs.fmtTemp(modelData.tmax) + " / " + modelData.rad + " W/m²"; font.pixelSize: 10; font.bold: true; color: "#0F172A" } }
                        RowLayout { Layout.fillWidth: true; Text { text: rootWindow.tr("soilColon"); color: "#334155"; font.pixelSize: 10; Layout.fillWidth: true } Text { text: modelData.smin + "% — " + modelData.smax + "%"; font.pixelSize: 10; font.bold: true; color: "#0F172A" } }
                    }
                }
            }
        }

        // Tabla de Cosechas Registradas
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: hvTableCol.implicitHeight + 16
            radius: 12
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

            ColumnLayout {
                id: hvTableCol
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                anchors.margins: 8; spacing: 4

                Text { text: rootWindow.tr("registeredHarvests"); color: "#0F172A"; font.pixelSize: 12; font.bold: true }

                Rectangle {
                    Layout.fillWidth: true; Layout.preferredHeight: 26; color: "#F1F5F9"
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 8; anchors.rightMargin: 8
                        Text { text: rootWindow.tr("colGhSector"); font.pixelSize: 10; font.bold: true; color: "#334155"; Layout.preferredWidth: 210 }
                        Text { text: rootWindow.tr("colCrop"); font.pixelSize: 10; font.bold: true; color: "#334155"; Layout.fillWidth: true }
                        Text { text: rootWindow.tr("colArea"); font.pixelSize: 10; font.bold: true; color: "#334155"; Layout.preferredWidth: 100 }
                        Text { text: rootWindow.tr("colEstimate"); font.pixelSize: 10; font.bold: true; color: "#334155"; Layout.preferredWidth: 100 }
                        Text { text: rootWindow.tr("colState"); font.pixelSize: 10; font.bold: true; color: "#334155"; Layout.preferredWidth: 130 }
                    }
                }

                Repeater {
                    model: Math.min(4, gcs.harvests.length)
                    delegate: RowLayout {
                        property var h: gcs.harvests[index]
                        Layout.fillWidth: true
                        Layout.leftMargin: 8; Layout.rightMargin: 8
                        Text { text: rootWindow.tr(h.gh) + " · " + rootWindow.tr(h.sector); font.pixelSize: 11; font.bold: true; color: "#0F172A"; Layout.preferredWidth: 210 }
                        Text { text: h.crop; font.pixelSize: 11; color: "#334155"; Layout.fillWidth: true }
                        Text { text: h.area + " m²"; font.pixelSize: 11; color: "#334155"; Layout.preferredWidth: 100 }
                        Text { text: h.estKg + " kg"; font.pixelSize: 11; font.bold: true; color: "#0F172A"; Layout.preferredWidth: 100 }
                        Item {
                            Layout.preferredWidth: 130; Layout.preferredHeight: 22
                            Rectangle {
                                height: 20; width: hvStTxt.implicitWidth + 12; radius: 5; color: "#ECFDF5"
                                Text { id: hvStTxt; anchors.centerIn: parent; text: rootWindow.tr(h.state); font.pixelSize: 10; font.bold: true; color: "#065F46" }
                            }
                        }
                        Row {
                            spacing: 4
                            Layout.alignment: Qt.AlignVCenter

                            // Botón Editar cosecha (verde sólido, protagonista)
                            Rectangle {
                                width: 24; height: 24; radius: 6
                                color: editHvMouse.containsMouse ? "#047857" : "#059669"

                                Text {
                                    anchors.centerIn: parent
                                    text: "✎"
                                    color: "#FFFFFF"
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                MouseArea {
                                    id: editHvMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        rootWindow.editingHarvest = h
                                        rootWindow.harvestModalOpen = true
                                    }
                                }
                            }

                            // Botón Eliminar cosecha (discreto)
                            Rectangle {
                                width: 24; height: 24; radius: 6
                                color: delHvMouse.containsMouse ? "#FEE2E2" : "transparent"
                                border.width: delHvMouse.containsMouse ? 0 : 1
                                border.color: "#E2E8F0"

                                Text {
                                    anchors.centerIn: parent
                                    text: "✕"
                                    color: delHvMouse.containsMouse ? "#B91C1C" : "#94A3B8"
                                    font.pixelSize: 11
                                    font.bold: true
                                }

                                MouseArea {
                                    id: delHvMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: gcs.deleteHarvest(h.id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}