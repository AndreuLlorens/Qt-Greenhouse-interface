import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: nexoRoot
    implicitHeight: nexoCol.implicitHeight
    height: nexoCol.implicitHeight
    property bool simDropdownOpen: false

    ColumnLayout {
        id: nexoCol
        width: parent.width
        spacing: 8

        // Cabecera de Nexo + Simulación Viva + Desplegable Simulador de Fallos + Exterior
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Column {
                Layout.fillWidth: true
                Text {
                    text: rootWindow.tr("nexoTitle")
                    color: gcs.highContrast ? "#000000" : "#0F172A"
                    font.pixelSize: 17
                    font.bold: true
                }
            }

            // Botón Simulación Viva / Pausada
            Rectangle {
                Layout.preferredHeight: 30
                Layout.preferredWidth: liveSimRow.width + 18
                radius: 10
                color: gcs.liveSimRunning ? "#ECFDF5" : "#F1F5F9"
                border.width: 1
                border.color: gcs.liveSimRunning ? "#6EE7B7" : "#CBD5E1"

                Row {
                    id: liveSimRow
                    anchors.centerIn: parent
                    spacing: 6
                    Rectangle {
                        width: 8; height: 8; radius: 4
                        anchors.verticalCenter: parent.verticalCenter
                        color: gcs.liveSimRunning ? "#10B981" : "#94A3B8"
                    }
                    Text {
                        text: gcs.liveSimRunning ? rootWindow.tr("liveSim") : rootWindow.tr("pausedSim")
                        color: gcs.liveSimRunning ? "#064E3B" : "#475569"
                        font.pixelSize: 11
                        font.bold: true
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: gcs.toggleLiveSimulation()
                }
            }

            // Botón Simulador de Fallos
            Rectangle {
                id: simFaultBtn
                Layout.preferredHeight: 30
                Layout.preferredWidth: simBtnRow.width + 20
                radius: 10
                color: "#FBBF24"

                Row {
                    id: simBtnRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "⚡"; color: "#020617"; font.pixelSize: 12; font.bold: true }
                    Text { text: rootWindow.tr("simFaults"); color: "#020617"; font.pixelSize: 11; font.bold: true }
                    Text { text: "▾"; color: "#020617"; font.pixelSize: 11; font.bold: true }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: nexoRoot.simDropdownOpen = !nexoRoot.simDropdownOpen
                }
            }

            // Tarjeta Exterior Finca
            Rectangle {
                Layout.preferredHeight: 30
                Layout.preferredWidth: extInfoText.width + 20
                radius: 10
                color: "#FFFFFF"
                border.width: gcs.highContrast ? 2 : 1
                border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

                Text {
                    id: extInfoText
                    anchors.centerIn: parent
                    text: rootWindow.tr("extFarm") + ": " + gcs.fmtTemp(gcs.exteriorTempC) + " · " + rootWindow.tr("extHum") + ": " + gcs.exteriorHumidity + "%"
                    color: "#1E293B"
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        // Rejilla de 3 Invernaderos lado a lado
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Repeater {
                model: 3
                delegate: Rectangle {
                    id: ghCard
                    property var gh: gcs.greenhouses[index]
                    property double tempC: gh.tempIntC
                    property double optMin: gh.optTempMin
                    property double optMax: gh.optTempMax
                    property double frostC: gh.frostThresholdC
                    property bool hasCriticalFault: gh.pumpB1Status !== "OK" || tempC <= frostC || gcs.waterCutActive
                    property bool hasModerateAlert: !hasCriticalFault && (
                        tempC < optMin || tempC > optMax ||
                        gh.sectors[0].soilPct < 45 || gh.sectors[1].soilPct < 45 || gh.sectors[2].soilPct < 45
                    )

                    Layout.fillWidth: true
                    Layout.preferredHeight: cardContentCol.implicitHeight
                    radius: 12
                    color: "#FFFFFF"
                    border.width: gcs.highContrast ? 2 : 1
                    border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"
                    clip: true

                    ColumnLayout {
                        id: cardContentCol
                        width: parent.width
                        spacing: 0

                        // Cabecera de tarjeta de invernadero
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 42
                            color: ghCard.hasCriticalFault ? "#FEF2F2" : (ghCard.hasModerateAlert ? "#FFFBEB" : "#ECFDF5")

                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width; height: 1
                                color: ghCard.hasCriticalFault ? "#FECACA" : (ghCard.hasModerateAlert ? "#FCD34D" : "#D1FAE5")
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 6

                                Column {
                                    Layout.fillWidth: true
                                    Text {
                                        text: rootWindow.tr(gh.name)
                                        color: "#0F172A"
                                        font.pixelSize: 13
                                        font.bold: true
                                    }
                                    Text {
                                        text: gh.cropSummary
                                        color: "#475569"
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                        width: parent.width
                                    }
                                }

                                Rectangle {
                                    Layout.preferredHeight: 20
                                    Layout.preferredWidth: stBadgeTxt.implicitWidth + 14
                                    radius: 10
                                    color: ghCard.hasCriticalFault ? "#DC2626" : (ghCard.hasModerateAlert ? "#FBBF24" : "#047857")
                                    Text {
                                        id: stBadgeTxt
                                        anchors.centerIn: parent
                                        text: ghCard.hasCriticalFault ? rootWindow.tr("statusFaultBadge") : (ghCard.hasModerateAlert ? rootWindow.tr("statusAlertBadge") : rootWindow.tr("statusOk"))
                                        color: ghCard.hasModerateAlert ? "#020617" : "#FFFFFF"
                                        font.pixelSize: 9
                                        font.bold: true
                                    }
                                }
                            }
                        }

                        // Cuerpo de Sensores + Actuadores + Botón Abrir
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.margins: 10
                            spacing: 7

                            // 1. INDICADOR DE TEMPERATURA DESTACADO POR TAMAÑO
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 68
                                radius: 10
                                color: tempC <= frostC ? "#FEF2F2" : ((tempC < optMin || tempC > optMax) ? "#FFFBEB" : "#ECFDF5")
                                border.width: 1
                                border.color: tempC <= frostC ? "#F87171" : ((tempC < optMin || tempC > optMax) ? "#FBBF24" : "#6EE7B7")

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 4

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Column {
                                            Layout.fillWidth: true
                                            Text {
                                                text: rootWindow.tr("tempInt")
                                                color: "#334155"
                                                font.pixelSize: 10
                                                font.bold: true
                                            }
                                            Text {
                                                text: rootWindow.tr("optimal") + ": " + gcs.fmtTemp(optMin) + " – " + gcs.fmtTemp(optMax)
                                                color: "#475569"
                                                font.pixelSize: 10
                                            }
                                        }
                                        Column {
                                            Layout.alignment: Qt.AlignHCenter
                                            Text {
                                                text: gcs.fmtTemp(tempC)
                                                color: tempC <= frostC ? "#991B1B" : ((tempC < optMin || tempC > optMax) ? "#78350F" : "#064E3B")
                                                font.pixelSize: 22
                                                font.bold: true
                                            }
                                            Rectangle {
                                                anchors.right: parent.right
                                                height: 15
                                                width: tLvlTxt.implicitWidth + 10
                                                radius: 4
                                                color: tempC <= frostC ? "#DC2626" : ((tempC < optMin || tempC > optMax) ? "#FBBF24" : "#047857")
                                                Text {
                                                    id: tLvlTxt
                                                    anchors.centerIn: parent
                                                    text: tempC <= frostC ? rootWindow.tr("frostFault") : (tempC < optMin ? rootWindow.tr("lowAlert") : (tempC > optMax ? rootWindow.tr("highAlert") : rootWindow.tr("optimalBadge")))
                                                    color: (tempC > frostC && (tempC < optMin || tempC > optMax)) ? "#020617" : "#FFFFFF"
                                                    font.pixelSize: 8
                                                    font.bold: true
                                                }
                                            }
                                        }
                                    }

                                    // Barra graduada de temperatura
                                    Item {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 10
                                        property real pct: Math.max(0.04, Math.min(0.96, tempC / 40.0))

                                        Rectangle {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width; height: 7; radius: 4
                                            color: "#E2E8F0"; border.width: 1; border.color: "#CBD5E1"
                                            Rectangle {
                                                width: parent.width * parent.parent.pct
                                                height: parent.height; radius: 4
                                                color: tempC <= frostC ? "#2563EB" : "#0F766E"
                                            }
                                        }
                                        Rectangle {
                                            width: 4; height: 12; radius: 2
                                            color: "#0F172A"
                                            x: (parent.width * parent.pct) - 2
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                            }

                            // 2. HUMEDAD INTERIOR
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: rootWindow.tr("humInt"); color: "#334155"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                                    Text { text: gh.humIntPct + "%"; color: "#0F172A"; font.pixelSize: 11; font.bold: true }
                                }
                                Item {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 10
                                    property real pct: Math.max(0.04, Math.min(0.96, gh.humIntPct / 100.0))
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width; height: 7; radius: 4
                                        color: "#E2E8F0"; border.width: 1; border.color: "#CBD5E1"
                                        Rectangle {
                                            width: parent.width * parent.parent.pct
                                            height: parent.height; radius: 4
                                            color: "#0D9488"
                                        }
                                    }
                                    Rectangle {
                                        width: 4; height: 11; radius: 2; color: "#0F172A"
                                        x: (parent.width * parent.pct) - 2
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                            }

                            // 3. HUMEDAD SUELO (SECTORES A / B / C)
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3
                                Text { text: rootWindow.tr("soilHum"); color: "#334155"; font.pixelSize: 10; font.bold: true }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    Repeater {
                                        model: 3
                                        delegate: Row {
                                            property var sec: gh.sectors[index]
                                            property bool isLow: sec.soilPct < 45
                                            spacing: 5
                                            Column {
                                                spacing: 1
                                                Text {
                                                    text: sec.name.replace("Sector ", "")
                                                    color: "#64748B"; font.pixelSize: 9; font.bold: true
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                }
                                                Rectangle {
                                                    width: 22; height: 26; radius: 4
                                                    color: "#F1F5F9"; border.width: 1; border.color: "#334155"
                                                    clip: true
                                                    Rectangle {
                                                        anchors.bottom: parent.bottom
                                                        width: parent.width
                                                        height: parent.height * Math.max(0.08, Math.min(1.0, sec.soilPct / 100.0))
                                                        color: isLow ? "#F59E0B" : "#0F766E"
                                                    }
                                                }
                                            }
                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: Number(sec.soilPct).toFixed(1) + '%'
                                                color: "#0F172A"
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                        }
                                    }
                                }
                            }

                            // 4. RADIACIÓN SOLAR
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: rootWindow.tr("radiation"); color: "#334155"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                                    Text { text: gh.radiationWm2 + " W/m²"; color: "#0F172A"; font.pixelSize: 11; font.bold: true }
                                }
                                Item {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 10
                                    property real radPct: Math.max(0.04, Math.min(0.96, gh.radiationWm2 / 900.0))
                                    property real critPct: Math.max(0.10, Math.min(0.92, gh.radiationCritWm2 / 900.0))
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width; height: 7; radius: 4
                                        color: "#E2E8F0"; border.width: 1; border.color: "#CBD5E1"
                                        Rectangle {
                                            width: parent.width * parent.parent.radPct
                                            height: parent.height; radius: 4
                                            gradient: Gradient
                                            {
                                                orientation: Gradient.Horizontal
                                                GradientStop{position: 0.0; color: "#10B981"}
                                                GradientStop{position: 1.0; color: "#047857"}
                                            }
                                        }
                                    }
                                    Rectangle {
                                        width: 2; height: 12; color: "#0F172A"
                                        x: (parent.width * parent.critPct) - 1
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                }
                                Text {
                                    Layout.alignment: Qt.AlignRight
                                    text: rootWindow.tr("critShort") + " (" + gh.radiationCritWm2 + " W/m²)"
                                    color: "#334155"
                                    font.pixelSize: 9
                                    font.bold: true
                                }
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                            // 5. ESTADO DE ACTUADORES (Verde activo / Gris apagado / Rojo avería)
                            Text {
                                text: rootWindow.tr("actuatorsStatus")
                                color: "#64748B"
                                font.pixelSize: 9
                                font.bold: true
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 5
                                rowSpacing: 4

                                // Bomba B1
                                Rectangle {
                                    id: b1Box
                                    property bool isFault: gcs.waterCutActive || gh.pumpB1Status !== "OK"
                                    property bool isOn: !isFault && gh.pumpB1On
                                    Layout.fillWidth: true; Layout.preferredHeight: 23; radius: 6
                                    color: isFault ? "#FEE2E2" : (isOn ? "#ECFDF5" : "#F1F5F9")
                                    border.width: 1
                                    border.color: isFault ? "#F87171" : (isOn ? "#6EE7B7" : "#E2E8F0")
                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                                        Text { text: rootWindow.tr("pumpB1"); font.pixelSize: 10; font.bold: true; color: b1Box.isFault ? "#7F1D1D" : (b1Box.isOn ? "#064E3B" : "#64748B"); Layout.fillWidth: true }
                                        Rectangle { width: 6; height: 6; radius: 3; color: b1Box.isFault ? "#DC2626" : (b1Box.isOn ? "#10B981" : "#94A3B8") }
                                        Text { text: b1Box.isFault ? (gcs.waterCutActive ? rootWindow.tr("blockedShort") : rootWindow.tr("faultShort")) : (b1Box.isOn ? "On" : "Off"); font.pixelSize: 10; font.bold: true; color: b1Box.isFault ? "#7F1D1D" : (b1Box.isOn ? "#064E3B" : "#64748B") }
                                    }
                                }

                                // Válvulas
                                Rectangle {
                                    id: valvesBox
                                    property bool isOpen: gh.valveV1Open || gh.valveV2Open
                                    Layout.fillWidth: true; Layout.preferredHeight: 23; radius: 6
                                    color: isOpen ? "#ECFDF5" : "#F1F5F9"
                                    border.width: 1
                                    border.color: isOpen ? "#6EE7B7" : "#E2E8F0"
                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                                        Text { text: rootWindow.tr("valves"); font.pixelSize: 10; font.bold: true; color: valvesBox.isOpen ? "#064E3B" : "#64748B"; Layout.fillWidth: true }
                                        Rectangle { width: 6; height: 6; radius: 3; color: valvesBox.isOpen ? "#10B981" : "#94A3B8" }
                                        Text {
                                            text: (gh.valveV1Open && gh.valveV2Open) ? rootWindow.tr("openV1V2")
                                                : (gh.valveV1Open ? rootWindow.tr("openV1")
                                                : (gh.valveV2Open ? rootWindow.tr("openV2")
                                                : rootWindow.tr("closed")))
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: valvesBox.isOpen ? "#064E3B" : "#64748B"
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                // Calefacción
                                Rectangle {
                                    id: heatBox
                                    property bool isOn: gh.heatingOn
                                    Layout.fillWidth: true; Layout.preferredHeight: 23; radius: 6
                                    color: isOn ? "#ECFDF5" : "#F1F5F9"
                                    border.width: 1
                                    border.color: isOn ? "#6EE7B7" : "#E2E8F0"
                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                                        Text { text: rootWindow.tr("heating"); font.pixelSize: 10; font.bold: true; color: heatBox.isOn ? "#064E3B" : "#64748B"; Layout.fillWidth: true }
                                        Rectangle { width: 6; height: 6; radius: 3; color: heatBox.isOn ? "#10B981" : "#94A3B8" }
                                        Text { text: heatBox.isOn ? "On" : "Off"; font.pixelSize: 10; font.bold: true; color: heatBox.isOn ? "#064E3B" : "#64748B" }
                                    }
                                }

                                // Ventanas
                                Rectangle {
                                    id: winBox
                                    property bool isOpen: gh.windowsPct > 0
                                    Layout.fillWidth: true; Layout.preferredHeight: 23; radius: 6
                                    color: isOpen ? "#ECFDF5" : "#F1F5F9"
                                    border.width: 1
                                    border.color: isOpen ? "#6EE7B7" : "#E2E8F0"
                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                                        Text { text: rootWindow.tr("windows"); font.pixelSize: 10; font.bold: true; color: winBox.isOpen ? "#064E3B" : "#64748B"; Layout.fillWidth: true }
                                        Rectangle { width: 6; height: 6; radius: 3; color: winBox.isOpen ? "#10B981" : "#94A3B8" }
                                        Text { text: winBox.isOpen ? (rootWindow.tr("openShort") + " " + gh.windowsPct + "%") : (rootWindow.tr("closedShort") + " 0%"); font.pixelSize: 10; font.bold: true; color: winBox.isOpen ? "#064E3B" : "#64748B" }
                                    }
                                }

                                // Mallas de sombreo (2 columnas)
                                Rectangle {
                                    id: screenBox
                                    property bool isOpen: gh.screensPct > 0
                                    Layout.columnSpan: 2
                                    Layout.fillWidth: true; Layout.preferredHeight: 23; radius: 6
                                    color: isOpen ? "#ECFDF5" : "#F1F5F9"
                                    border.width: 1
                                    border.color: isOpen ? "#6EE7B7" : "#E2E8F0"
                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                                        Text { text: rootWindow.tr("screens"); font.pixelSize: 10; font.bold: true; color: screenBox.isOpen ? "#064E3B" : "#64748B"; Layout.fillWidth: true }
                                        Rectangle { width: 6; height: 6; radius: 3; color: screenBox.isOpen ? "#10B981" : "#94A3B8" }
                                        Text { text: screenBox.isOpen ? (rootWindow.tr("deployedShort") + " " + gh.screensPct + "%") : (rootWindow.tr("retractedShort") + " 0%"); font.pixelSize: 10; font.bold: true; color: screenBox.isOpen ? "#064E3B" : "#64748B" }
                                    }
                                }
                            }

                            // Botón Abrir Invernadero
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 30
                                radius: 9
                                color: openGhMouse.containsMouse ? "#065F46" : "#047857"
                                Text {
                                    anchors.centerIn: parent
                                    text: rootWindow.tr("openGh") + "  ›"
                                    color: "#FFFFFF"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                                MouseArea {
                                    id: openGhMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: gcs.openGreenhouseDetail(gh.id)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Menú desplegable del Simulador de Fallos
    Rectangle {
        visible: nexoRoot.simDropdownOpen
        anchors.top: parent.top
        anchors.topMargin: 34
        anchors.right: parent.right
        anchors.rightMargin: 210
        width: 315
        height: simMenuCol.height + 14
        radius: 12
        color: "#FFFFFF"
        border.width: 1
        border.color: "#CBD5E1"
        z: 50

        Column {
            id: simMenuCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 7
            spacing: 4

            Text {
                text: rootWindow.tr("simAlertTitle")
                color: "#64748B"
                font.pixelSize: 10
                font.bold: true
            }
            Rectangle { width: parent.width; height: 1; color: "#F1F5F9" }

            Repeater {
                model: [
                    { key: "helada", labelKey: "simFrost", code: "ERR-TH01", fg: "#B91C1C", bg: "#FEE2E2", hover: "#FEF2F2" },
                    { key: "bomba", labelKey: "simPump", code: "ERR-PM02", fg: "#B91C1C", bg: "#FEE2E2", hover: "#FEF2F2" },
                    { key: "sensor", labelKey: "simSensor", code: "ERR-SN03", fg: "#92400E", bg: "#FDE68A", hover: "#FFFBEB" },
                    { key: "agua", labelKey: "simWater", code: "ERR-HY04", fg: "#B91C1C", bg: "#FEE2E2", hover: "#FEF2F2" },
                    { key: "reset", labelKey: "simReset", code: "", fg: "#047857", bg: "transparent", hover: "#ECFDF5" }
                ]
                delegate: Rectangle {
                    width: parent.width; height: 28; radius: 7
                    color: itemM.containsMouse ? modelData.hover : "transparent"

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                        Text {
                            text: rootWindow.tr(modelData.labelKey)
                            color: modelData.fg
                            font.pixelSize: 11
                            font.bold: true
                            Layout.fillWidth: true
                        }
                        Rectangle {
                            visible: modelData.code !== ""
                            height: 17; width: cTxt.implicitWidth + 8; radius: 4
                            color: modelData.bg
                            Text {
                                id: cTxt
                                anchors.centerIn: parent
                                text: modelData.code
                                color: modelData.fg
                                font.pixelSize: 9
                                font.bold: true
                                font.family: "Consolas"
                            }
                        }
                    }

                    MouseArea {
                        id: itemM
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            nexoRoot.simDropdownOpen = false
                            gcs.simulateFault(modelData.key)
                        }
                    }
                }
            }
        }
    }
}