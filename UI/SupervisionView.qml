import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: supRoot
    implicitHeight: supCol.implicitHeight
    height: supCol.implicitHeight

    property var gh: {
        for (var i = 0; i < gcs.greenhouses.length; ++i) {
            if (gcs.greenhouses[i].id === gcs.selectedGhId)
                return gcs.greenhouses[i]
        }
        return gcs.greenhouses[0]
    }

    property bool tempIsFrost: gh.tempIntC <= gh.frostThresholdC
    property bool tempIsAlert: !tempIsFrost && (gh.tempIntC < gh.optTempMin || gh.tempIntC > gh.optTempMax)
    property string tempStatusLabel: {
        if (tempIsFrost) return rootWindow.tr("frostFault")
        if (gh.tempIntC < gh.optTempMin) return rootWindow.tr("lowAlert")
        if (gh.tempIntC > gh.optTempMax) return rootWindow.tr("highAlert")
        return rootWindow.tr("optimalBadge")
    }

    property string valvesSummary: {
        if (gh.valveV1Open && gh.valveV2Open) return rootWindow.tr("openV1V2")
        if (gh.valveV1Open) return rootWindow.tr("openV1")
        if (gh.valveV2Open) return rootWindow.tr("openV2")
        return rootWindow.tr("closed")
    }

    function isFaultValue(statusText, faultFlag) {
        if (faultFlag === true)
            return true
        if (statusText === undefined || statusText === null)
            return false
        var s = String(statusText).toLowerCase()
        return s.indexOf("aver") !== -1
            || s.indexOf("fallo") !== -1
            || s.indexOf("crít") !== -1
            || s.indexOf("crit") !== -1
            || s.indexOf("error") !== -1
            || s.indexOf("bloq") !== -1
            || s.indexOf("fault") !== -1
    }

    function formatFaultText(statusText, fallbackText) {
        if (statusText !== undefined && statusText !== null && isFaultValue(statusText, false)) {
            var s = String(statusText).trim()
            return s.charAt(0).toUpperCase() + s.slice(1).toLowerCase()
        }
        return fallbackText
    }

    function firstFaultText(statusList, fallbackText) {
        for (var i = 0; i < statusList.length; ++i) {
            if (isFaultValue(statusList[i], false)) {
                var s = String(statusList[i]).trim()
                return s.charAt(0).toUpperCase() + s.slice(1).toLowerCase()
            }
        }
        return fallbackText
    }

    ColumnLayout {
        id: supCol
        width: parent.width
        spacing: 10

        // Barra superior de selección de invernadero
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

                Rectangle {
                    height: 30; width: backNexoTxt.implicitWidth + 20; radius: 8
                    color: "#F1F5F9"
                    Text {
                        id: backNexoTxt
                        anchors.centerIn: parent
                        text: rootWindow.tr("backHome")
                        color: "#1E293B"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: gcs.navigateTo("nexo")
                    }
                }

                Repeater {
                    model: 3
                    delegate: Rectangle {
                        property var item: gcs.greenhouses[index]
                        property bool sel: item.id === supRoot.gh.id
                        height: 30; width: tabTxt.implicitWidth + 22; radius: 8
                        color: sel ? "#047857" : "#F1F5F9"
                        Text {
                            id: tabTxt
                            anchors.centerIn: parent
                            text: rootWindow.tr(item.name)
                            color: sel ? "#FFFFFF" : "#334155"
                            font.pixelSize: 11
                            font.bold: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: gcs.selectGreenhouse(item.id)
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    height: 28; width: extSupTxt.implicitWidth + 18; radius: 8
                    color: "#F1F5F9"
                    Text {
                        id: extSupTxt
                        anchors.centerIn: parent
                        text: rootWindow.tr("exteriorShort") + ": " + gcs.fmtTemp(gcs.exteriorTempC) + " · " + gcs.exteriorHumidity + "%"
                        color: "#1E293B"
                        font.pixelSize: 11
                        font.bold: true
                    }
                }

                Rectangle {
                    height: 30; width: goCtrlTxt.implicitWidth + 22; radius: 8
                    color: "#047857"
                    Text {
                        id: goCtrlTxt
                        anchors.centerIn: parent
                        text: rootWindow.tr("manualControlArrow")
                        color: "#FFFFFF"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: gcs.navigateTo("control")
                    }
                }
            }
        }

        // Tarjeta principal de supervisión detallada
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: detailCol.implicitHeight + 28
            radius: 14
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

            ColumnLayout {
                id: detailCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
                spacing: 12

                // Cabecera del invernadero
                RowLayout {
                    Layout.fillWidth: true
                    Column {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: rootWindow.tr(supRoot.gh.name)
                            color: "#0F172A"
                            font.pixelSize: 18
                            font.bold: true
                        }
                        Text {
                            text: supRoot.gh.cropSummary
                            color: "#64748B"
                            font.pixelSize: 12
                        }
                    }
                    Rectangle {
                        height: 28; width: optRangeTxt.implicitWidth + 22; radius: 14
                        color: "#047857"
                        Text {
                            id: optRangeTxt
                            anchors.centerIn: parent
                            text: rootWindow.tr("optimal") + ": " + gcs.fmtTemp(supRoot.gh.optTempMin) + " — " + gcs.fmtTemp(supRoot.gh.optTempMax)
                            color: "#FFFFFF"
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                // Cuerpo en 2 columnas: Sensores (izquierda) y Actuadores/Detalle (derecha)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    // COLUMNA IZQUIERDA (58%): Sensores climáticos y de sustrato
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 58
                        Layout.alignment: Qt.AlignTop
                        spacing: 12

                        // 1. Tarjeta destacada de Temperatura interior con barra graduada
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 92
                            radius: 12
                            color: supRoot.tempIsFrost ? "#FEF2F2" : (supRoot.tempIsAlert ? "#FFFBEB" : "#ECFDF5")
                            border.width: 1
                            border.color: supRoot.tempIsFrost ? "#FCA5A5" : (supRoot.tempIsAlert ? "#FCD34D" : "#6EE7B7")

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    Column {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text {
                                            text: rootWindow.tr("tempInt")
                                            color: "#1E293B"
                                            font.pixelSize: 12
                                            font.bold: true
                                        }
                                        Text {
                                            text: rootWindow.tr("optimalRange") + ": " + gcs.fmtTemp(supRoot.gh.optTempMin) + " – " + gcs.fmtTemp(supRoot.gh.optTempMax)
                                            color: "#475569"
                                            font.pixelSize: 11
                                        }
                                    }

                                    Column {
                                        spacing: 3
                                        Text {
                                            anchors.right: parent.right
                                            text: gcs.fmtTemp(supRoot.gh.tempIntC)
                                            color: supRoot.tempIsFrost ? "#991B1B" : (supRoot.tempIsAlert ? "#78350F" : "#064E3B")
                                            font.pixelSize: 24
                                            font.bold: true
                                        }
                                        Rectangle {
                                            anchors.right: parent.right
                                            height: 18
                                            width: tempBadgeTxt.implicitWidth + 12
                                            radius: 5
                                            color: supRoot.tempIsFrost ? "#DC2626" : (supRoot.tempIsAlert ? "#F59E0B" : "#047857")
                                            Text {
                                                id: tempBadgeTxt
                                                anchors.centerIn: parent
                                                text: supRoot.tempStatusLabel
                                                color: "#FFFFFF"
                                                font.pixelSize: 10
                                                font.bold: true
                                            }
                                        }
                                    }
                                }

                                // Barra graduada de temperatura
                                Item {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 16
                                    property real normPos: Math.max(0.02, Math.min(0.98, (supRoot.gh.tempIntC - 0.0) / 40.0))

                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width
                                        height: 7
                                        radius: 3.5
                                        gradient: Gradient {
                                            orientation: Gradient.Horizontal
                                            GradientStop { position: 0.0; color: "#0284C7" }
                                            GradientStop { position: 0.35; color: "#10B981" }
                                            GradientStop { position: 0.65; color: "#F59E0B" }
                                            GradientStop { position: 1.0; color: "#EF4444" }
                                        }
                                    }

                                    // Aguja de posición actual
                                    Rectangle {
                                        x: parent.width * parent.normPos - 1.5
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 3
                                        height: 14
                                        radius: 1.5
                                        color: "#0F172A"
                                    }
                                }
                            }
                        }

                        // 2. Humedad interior con barra de progreso
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: rootWindow.tr("humInt")
                                    color: "#334155"
                                    font.pixelSize: 11
                                    font.bold: true
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: supRoot.gh.humIntPct + "%"
                                    color: "#0F172A"
                                    font.pixelSize: 12
                                    font.bold: true
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 14
                                property real humRatio: Math.max(0.0, Math.min(1.0, supRoot.gh.humIntPct / 100.0))

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    height: 7
                                    radius: 3.5
                                    color: "#E2E8F0"

                                    Rectangle {
                                        width: parent.width * parent.parent.humRatio
                                        height: parent.height
                                        radius: 3.5
                                        color: "#059669"
                                    }
                                }

                                Rectangle {
                                    x: parent.width * parent.humRatio - 1.5
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 3
                                    height: 13
                                    radius: 1.5
                                    color: "#0F172A"
                                }
                            }
                        }

                        // 3. Humedad del suelo por sectores (A / B / C)
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: rootWindow.tr("soilHum")
                                color: "#334155"
                                font.pixelSize: 11
                                font.bold: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Repeater {
                                    model: 3
                                    delegate: Rectangle {
                                        property var sec: supRoot.gh.sectors[index]
                                        property string letter: index === 0 ? "A" : (index === 1 ? "B" : "C")

                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.preferredWidth: 1
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: secRow.implicitHeight + 14
                                        radius: 8
                                        color: "#F8FAFC"
                                        border.width: 1
                                        border.color: "#E2E8F0"

                                        RowLayout {
                                            id: secRow
                                            anchors.fill: parent
                                            anchors.margins: 7
                                            spacing: 8

                                            Column {
                                                spacing: 3
                                                Layout.alignment: Qt.AlignVCenter

                                                Text {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    text: letter
                                                    color: "#64748B"
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                }
                                                Rectangle {
                                                    width: 16
                                                    height: 26
                                                    radius: 4
                                                    color: "#E2E8F0"
                                                    border.width: 1
                                                    border.color: "#CBD5E1"

                                                    Rectangle {
                                                        anchors.bottom: parent.bottom
                                                        anchors.left: parent.left
                                                        anchors.right: parent.right
                                                        anchors.margins: 1
                                                        height: Math.max(4, (parent.height - 2) * Math.min(1.0, sec.soilPct / 100.0))
                                                        radius: 3
                                                        color: sec.soilPct < 45 ? "#D97706" : "#047857"
                                                    }
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                Layout.alignment: Qt.AlignVCenter
                                                spacing: 2

                                                Text {
                                                    text: Number(sec.soilPct).toFixed(1) + "%"
                                                    color: "#0F172A"
                                                    font.pixelSize: 12
                                                    font.bold: true
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    text: sec.crop
                                                    color: "#64748B"
                                                    font.pixelSize: 10
                                                    wrapMode: Text.WordWrap
                                                    maximumLineCount: 2
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // 4. Radiación solar con indicador crítico
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: rootWindow.tr("radiation")
                                    color: "#334155"
                                    font.pixelSize: 11
                                    font.bold: true
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: supRoot.gh.radiationWm2 + " W/m²"
                                    color: "#0F172A"
                                    font.pixelSize: 12
                                    font.bold: true
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 14
                                property real radRatio: Math.max(0.0, Math.min(1.0, supRoot.gh.radiationWm2 / 1000.0))
                                property real critRatio: Math.max(0.05, Math.min(0.95, supRoot.gh.radiationCritWm2 / 1000.0))

                                Rectangle {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    height: 7
                                    radius: 3.5
                                    color: "#E2E8F0"

                                    Rectangle {
                                        width: parent.width * parent.parent.radRatio
                                        height: parent.height
                                        radius: 3.5
                                        gradient: Gradient {
                                            orientation: Gradient.Horizontal
                                            GradientStop { position: 0.0; color: "#10B981" }
                                            GradientStop { position: 1.0; color: "#047857" }
                                        }
                                    }
                                }

                                // Marca de radiación crítica
                                Rectangle {
                                    x: parent.width * parent.critRatio - 1
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 2
                                    height: 13
                                    color: "#0F172A"
                                }
                            }

                            Text {
                                Layout.alignment: Qt.AlignRight
                                text: rootWindow.tr("critShort") + " (" + supRoot.gh.radiationCritWm2 + " W/m²)"
                                color: "#64748B"
                                font.pixelSize: 10
                                font.bold: true
                            }
                        }
                    }

                    // COLUMNA DERECHA (42%): Estado de actuadores (Rojo = fallo/crítico, Verde = activo, Gris = apagado)
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 42
                        Layout.alignment: Qt.AlignTop
                        spacing: 10

                        Text {
                            text: rootWindow.tr("actuatorsStatus")
                            color: "#475569"
                            font.pixelSize: 11
                            font.bold: true
                        }

                        // Cuadrícula 2x2 de tarjetas de estado
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 8
                            rowSpacing: 8

                            // Tarjeta Bomba B1
                            Rectangle {
                                id: pumpB1Card
                                Layout.fillWidth: true
                                Layout.preferredHeight: 34
                                radius: 8
                                property bool isFault: gcs.waterCutActive
                                    || (supRoot.gh.pumpB1Status !== undefined && supRoot.gh.pumpB1Status !== "OK")
                                    || supRoot.isFaultValue(supRoot.gh.pumpB1Status, supRoot.gh.pumpB1Fault)
                                property bool isOn: !isFault && supRoot.gh.pumpB1On
                                color: isFault ? "#FEE2E2" : (isOn ? "#ECFDF5" : "#F8FAFC")
                                border.width: isFault && gcs.highContrast ? 2 : 1
                                border.color: isFault ? (gcs.highContrast ? "#B91C1C" : "#F87171") : (isOn ? "#6EE7B7" : "#CBD5E1")

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 5
                                    Text {
                                        text: rootWindow.tr("pumpB1")
                                        color: pumpB1Card.isFault ? "#7F1D1D" : (pumpB1Card.isOn ? "#064E3B" : "#334155")
                                        font.pixelSize: 11
                                        font.bold: pumpB1Card.isFault
                                        Layout.fillWidth: true
                                    }
                                    Rectangle {
                                        width: 6; height: 6; radius: 3
                                        color: pumpB1Card.isFault ? "#DC2626" : (pumpB1Card.isOn ? "#10B981" : "#94A3B8")
                                    }
                                    Text {
                                        text: pumpB1Card.isFault
                                            ? (gcs.waterCutActive && !supRoot.isFaultValue(supRoot.gh.pumpB1Status, supRoot.gh.pumpB1Fault)
                                               ? rootWindow.tr("blockedLabel")
                                               : supRoot.formatFaultText(supRoot.gh.pumpB1Status, rootWindow.tr("faultLabel")))
                                            : (pumpB1Card.isOn ? rootWindow.tr("activeStatus") : "Off")
                                        color: pumpB1Card.isFault ? "#7F1D1D" : (pumpB1Card.isOn ? "#047857" : "#64748B")
                                        font.pixelSize: 11
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                }
                            }

                            // Tarjeta Válvulas
                            Rectangle {
                                id: valvesCard
                                Layout.fillWidth: true
                                Layout.preferredHeight: 34
                                radius: 8
                                property bool hasStatusFault: supRoot.isFaultValue(supRoot.gh.valvesStatus, supRoot.gh.valvesFault)
                                    || supRoot.isFaultValue(supRoot.gh.valveV1Status, supRoot.gh.valveV1Fault)
                                    || supRoot.isFaultValue(supRoot.gh.valveV2Status, supRoot.gh.valveV2Fault)
                                property bool isFault: gcs.waterCutActive || hasStatusFault
                                property bool isOn: !isFault && (supRoot.gh.valveV1Open || supRoot.gh.valveV2Open)
                                color: isFault ? "#FEE2E2" : (isOn ? "#ECFDF5" : "#F8FAFC")
                                border.width: isFault && gcs.highContrast ? 2 : 1
                                border.color: isFault ? (gcs.highContrast ? "#B91C1C" : "#F87171") : (isOn ? "#6EE7B7" : "#CBD5E1")

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 5
                                    Text {
                                        text: rootWindow.tr("valves")
                                        color: valvesCard.isFault ? "#7F1D1D" : (valvesCard.isOn ? "#064E3B" : "#334155")
                                        font.pixelSize: 11
                                        font.bold: valvesCard.isFault
                                        Layout.fillWidth: true
                                    }
                                    Rectangle {
                                        width: 6; height: 6; radius: 3
                                        color: valvesCard.isFault ? "#DC2626" : (valvesCard.isOn ? "#10B981" : "#94A3B8")
                                    }
                                    Text {
                                        text: valvesCard.isFault
                                            ? (valvesCard.hasStatusFault
                                               ? supRoot.firstFaultText([supRoot.gh.valveV1Status, supRoot.gh.valveV2Status, supRoot.gh.valvesStatus], rootWindow.tr("faultShort"))
                                               : rootWindow.tr("noWater"))
                                            : supRoot.valvesSummary
                                        color: valvesCard.isFault ? "#7F1D1D" : (valvesCard.isOn ? "#047857" : "#64748B")
                                        font.pixelSize: 11
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                            // Tarjeta Calefacción
                                                        Rectangle {
                                                            id: heatingCard
                                                            Layout.fillWidth: true
                                                            Layout.preferredHeight: 34
                                                            radius: 8
                                                            property bool hasStatusFault: supRoot.isFaultValue(supRoot.gh.heatingStatus, supRoot.gh.heatingFault)
                                                            property bool isFault: hasStatusFault || (supRoot.tempIsFrost && !supRoot.gh.heatingOn)
                                                            property bool isOn: !isFault && supRoot.gh.heatingOn
                                                            color: isFault ? "#FEE2E2" : (isOn ? "#ECFDF5" : "#F8FAFC")
                                                            border.width: isFault && gcs.highContrast ? 2 : 1
                                                            border.color: isFault ? (gcs.highContrast ? "#B91C1C" : "#F87171") : (isOn ? "#6EE7B7" : "#CBD5E1")

                                                            RowLayout {
                                                                anchors.fill: parent
                                                                anchors.leftMargin: 10
                                                                anchors.rightMargin: 10
                                                                spacing: 5
                                                                Text {
                                                                    text: rootWindow.tr("heating")
                                                                    color: heatingCard.isFault ? "#7F1D1D" : (heatingCard.isOn ? "#064E3B" : "#334155")
                                                                    font.pixelSize: 11
                                                                    font.bold: heatingCard.isFault
                                                                    Layout.fillWidth: true
                                                                }
                                                                Rectangle {
                                                                    width: 6; height: 6; radius: 3
                                                                    color: heatingCard.isFault ? "#DC2626" : (heatingCard.isOn ? "#10B981" : "#94A3B8")
                                                                }
                                                                Text {
                                                                    text: heatingCard.isFault
                                                                        ? (heatingCard.hasStatusFault
                                                                           ? supRoot.formatFaultText(supRoot.gh.heatingStatus, rootWindow.tr("faultShort"))
                                                                           : rootWindow.tr("frostOff"))
                                                                        : (heatingCard.isOn ? "On" : "Off")
                                                                    color: heatingCard.isFault ? "#7F1D1D" : (heatingCard.isOn ? "#047857" : "#64748B")
                                                                    font.pixelSize: 11
                                                                    font.bold: true
                                                                    elide: Text.ElideRight
                                                                }
                                                            }
                                                        }

                                                        // Tarjeta Ventanas
                                                        Rectangle {
                                                            id: windowsCard
                                                            Layout.fillWidth: true
                                                            Layout.preferredHeight: 34
                                                            radius: 8
                                                            property bool hasStatusFault: supRoot.isFaultValue(supRoot.gh.windowsStatus, supRoot.gh.windowsFault)
                                                            property bool isFault: hasStatusFault || (supRoot.tempIsFrost && supRoot.gh.windowsPct > 0)
                                                            property bool isOn: !isFault && supRoot.gh.windowsPct > 0
                                                            color: isFault ? "#FEE2E2" : (isOn ? "#ECFDF5" : "#F8FAFC")
                                                            border.width: isFault && gcs.highContrast ? 2 : 1
                                                            border.color: isFault ? (gcs.highContrast ? "#B91C1C" : "#F87171") : (isOn ? "#6EE7B7" : "#CBD5E1")

                                                            RowLayout {
                                                                anchors.fill: parent
                                                                anchors.leftMargin: 10
                                                                anchors.rightMargin: 10
                                                                spacing: 5
                                                                Text {
                                                                    text: rootWindow.tr("windows")
                                                                    color: windowsCard.isFault ? "#7F1D1D" : (windowsCard.isOn ? "#064E3B" : "#334155")
                                                                    font.pixelSize: 11
                                                                    font.bold: windowsCard.isFault
                                                                    Layout.fillWidth: true
                                                                }
                                                                Rectangle {
                                                                    width: 6; height: 6; radius: 3
                                                                    color: windowsCard.isFault ? "#DC2626" : (windowsCard.isOn ? "#10B981" : "#94A3B8")
                                                                }
                                                                Text {
                                                                    text: windowsCard.isFault
                                                                        ? (windowsCard.hasStatusFault
                                                                           ? supRoot.formatFaultText(supRoot.gh.windowsStatus, rootWindow.tr("faultShort"))
                                                                           : (rootWindow.tr("criticalWord") + " " + supRoot.gh.windowsPct + "%"))
                                                                        : (windowsCard.isOn ? (rootWindow.tr("open") + " " + supRoot.gh.windowsPct + "%") : (rootWindow.tr("closed") + " 0%"))
                                                                    color: windowsCard.isFault ? "#7F1D1D" : (windowsCard.isOn ? "#047857" : "#64748B")
                                                                    font.pixelSize: 11
                                                                    font.bold: true
                                                                    elide: Text.ElideRight
                                                                }
                                                            }
                                                        }
                                                    }

                                                    // Tarjeta Mallas de sombreo (ancho completo)
                                                    Rectangle {
                                                        id: screensCard
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 34
                                                        radius: 8
                                                        property bool hasStatusFault: supRoot.isFaultValue(supRoot.gh.screensStatus, supRoot.gh.screensFault)
                                                        property bool isFault: hasStatusFault || (supRoot.gh.radiationWm2 >= supRoot.gh.radiationCritWm2 && supRoot.gh.screensPct === 0)
                                                        property bool isOn: !isFault && supRoot.gh.screensPct > 0
                                                        color: isFault ? "#FEE2E2" : (isOn ? "#ECFDF5" : "#F8FAFC")
                                                        border.width: isFault && gcs.highContrast ? 2 : 1
                                                        border.color: isFault ? (gcs.highContrast ? "#B91C1C" : "#F87171") : (isOn ? "#6EE7B7" : "#CBD5E1")

                                                        RowLayout {
                                                            anchors.fill: parent
                                                            anchors.leftMargin: 10
                                                            anchors.rightMargin: 10
                                                            spacing: 5
                                                            Text {
                                                                text: rootWindow.tr("shadeScreens")
                                                                color: screensCard.isFault ? "#7F1D1D" : (screensCard.isOn ? "#064E3B" : "#334155")
                                                                font.pixelSize: 11
                                                                font.bold: screensCard.isFault
                                                                Layout.fillWidth: true
                                                            }
                                                            Rectangle {
                                                                width: 6; height: 6; radius: 3
                                                                color: screensCard.isFault ? "#DC2626" : (screensCard.isOn ? "#10B981" : "#94A3B8")
                                                            }
                                                            Text {
                                                                text: screensCard.isFault
                                                                    ? (screensCard.hasStatusFault
                                                                       ? supRoot.formatFaultText(supRoot.gh.screensStatus, rootWindow.tr("faultShort"))
                                                                       : (rootWindow.tr("criticalRetracted") + " " + supRoot.gh.screensPct + "%"))
                                                                    : (screensCard.isOn ? (rootWindow.tr("deployedShort") + " " + supRoot.gh.screensPct + "%") : (rootWindow.tr("retracted") + " 0%"))
                                                                color: screensCard.isFault ? "#7F1D1D" : (screensCard.isOn ? "#047857" : "#64748B")
                                                                font.pixelSize: 11
                                                                font.bold: true
                                                                elide: Text.ElideRight
                                                            }
                                                        }
                                                    }

                                                    // Cuadro de Detalle de bombas y válvulas
                                                    Rectangle {
                                                        Layout.fillWidth: true
                                                        Layout.preferredHeight: 122
                                                        radius: 10
                                                        color: "#F8FAFC"
                                                        border.width: 1
                                                        border.color: "#E2E8F0"

                                                        ColumnLayout {
                                                            anchors.fill: parent
                                                            anchors.margins: 12
                                                            spacing: 8

                                                            Text {
                                                                text: rootWindow.tr("pumpsValvesDetail")
                                                                color: "#475569"
                                                                font.pixelSize: 11
                                                                font.bold: true
                                                            }

                                                            RowLayout {
                                                                id: b1DetailRow
                                                                Layout.fillWidth: true
                                                                property bool b1StatusFault: (supRoot.gh.pumpB1Status !== undefined && supRoot.gh.pumpB1Status !== "OK")
                                                                    || supRoot.isFaultValue(supRoot.gh.pumpB1Status, supRoot.gh.pumpB1Fault)
                                                                property bool b1Fault: gcs.waterCutActive || b1StatusFault
                                                                property bool b1Active: !b1Fault && supRoot.gh.pumpB1On
                                                                Text {
                                                                    text: rootWindow.tr("mainPumpB1")
                                                                    color: b1DetailRow.b1Fault ? "#7F1D1D" : "#334155"
                                                                    font.pixelSize: 12
                                                                    Layout.fillWidth: true
                                                                }
                                                                Text {
                                                                    text: (b1DetailRow.b1Fault
                                                                        ? (b1DetailRow.b1StatusFault
                                                                           ? supRoot.formatFaultText(supRoot.gh.pumpB1Status, rootWindow.tr("faultLabel"))
                                                                           : rootWindow.tr("blockedLabel"))
                                                                        : rootWindow.tr("operational")) + " (" + (b1DetailRow.b1Active ? "On" : "Off") + ")"
                                                                    color: b1DetailRow.b1Fault ? "#B91C1C" : (b1DetailRow.b1Active ? "#047857" : "#64748B")
                                                                    font.pixelSize: 12
                                                                    font.bold: true
                                                                }
                                                            }

                                                            RowLayout {
                                                                id: b2DetailRow
                                                                Layout.fillWidth: true
                                                                property bool b2StatusFault: supRoot.isFaultValue(supRoot.gh.pumpB2Status, supRoot.gh.pumpB2Fault)
                                                                property bool b2Fault: gcs.waterCutActive || b2StatusFault
                                                                property bool b2Active: !b2Fault && supRoot.gh.pumpB2On
                                                                Text {
                                                                    text: rootWindow.tr("backupPumpB2")
                                                                    color: b2DetailRow.b2Fault ? "#7F1D1D" : "#334155"
                                                                    font.pixelSize: 12
                                                                    Layout.fillWidth: true
                                                                }
                                                                Text {
                                                                    text: b2DetailRow.b2Fault
                                                                        ? (b2DetailRow.b2StatusFault
                                                                           ? (supRoot.formatFaultText(supRoot.gh.pumpB2Status, rootWindow.tr("faultLabel")) + " (Off)")
                                                                           : (rootWindow.tr("noWater") + " (Off)"))
                                                                        : (b2DetailRow.b2Active ? rootWindow.tr("onActive") : rootWindow.tr("offStandby"))
                                                                    color: b2DetailRow.b2Fault ? "#B91C1C" : (b2DetailRow.b2Active ? "#047857" : "#64748B")
                                                                    font.pixelSize: 12
                                                                    font.bold: true
                                                                }
                                                            }

                                                            RowLayout {
                                                                id: valvesDetailRow
                                                                Layout.fillWidth: true
                                                                property bool v1StatusFault: supRoot.isFaultValue(supRoot.gh.valveV1Status, supRoot.gh.valveV1Fault)
                                                                    || supRoot.isFaultValue(supRoot.gh.valvesStatus, supRoot.gh.valvesFault)
                                                                property bool v2StatusFault: supRoot.isFaultValue(supRoot.gh.valveV2Status, supRoot.gh.valveV2Fault)
                                                                    || supRoot.isFaultValue(supRoot.gh.valvesStatus, supRoot.gh.valvesFault)
                                                                property bool v1Fault: gcs.waterCutActive || v1StatusFault
                                                                property bool v2Fault: gcs.waterCutActive || v2StatusFault
                                                                property bool anyFault: v1Fault || v2Fault
                                                                property bool anyValveOpen: !anyFault && (supRoot.gh.valveV1Open || supRoot.gh.valveV2Open)
                                                                property string v1Txt: v1Fault
                                                                    ? (v1StatusFault ? supRoot.firstFaultText([supRoot.gh.valveV1Status, supRoot.gh.valvesStatus], rootWindow.tr("faultShort")) : rootWindow.tr("noWater"))
                                                                    : (supRoot.gh.valveV1Open ? rootWindow.tr("openSingle") : rootWindow.tr("closedSingle"))
                                                                property string v2Txt: v2Fault
                                                                    ? (v2StatusFault ? supRoot.firstFaultText([supRoot.gh.valveV2Status, supRoot.gh.valvesStatus], rootWindow.tr("faultShort")) : rootWindow.tr("noWater"))
                                                                    : (supRoot.gh.valveV2Open ? rootWindow.tr("openSingle") : rootWindow.tr("closedSingle"))
                                                                Text {
                                                                    text: rootWindow.tr("valvesV1V2Label")
                                                                    color: valvesDetailRow.anyFault ? "#7F1D1D" : "#334155"
                                                                    font.pixelSize: 12
                                                                    Layout.fillWidth: true
                                                                }
                                                                Text {
                                                                    text: valvesDetailRow.v1Txt + " / " + valvesDetailRow.v2Txt
                                                                    color: valvesDetailRow.anyFault ? "#B91C1C" : (valvesDetailRow.anyValveOpen ? "#047857" : "#64748B")
                                                                    font.pixelSize: 12
                                                                    font.bold: true
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }