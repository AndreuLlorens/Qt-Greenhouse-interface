import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: ctrlRoot
    implicitHeight: ctrlCol.implicitHeight
    height: ctrlCol.implicitHeight

    // Estado del pop-up de confirmación (calefacción <-> ventanas abiertas)
    property bool conflictPopupOpen: false
    property string pendingAction: ""      // "heating" | "windows"
    property string pendingGhId: ""
    property string pendingGhName: ""
    property int pendingCurrentPct: 0
    property int pendingTargetPct: 0

    function openConflictPopup(action, gh, targetPct) {
        pendingAction = action
        pendingGhId = gh.id
        pendingGhName = gh.name
        pendingCurrentPct = gh.windowsPct
        pendingTargetPct = targetPct
        conflictPopupOpen = true
        conflictBackdrop.forceActiveFocus()
    }

    function closeConflictPopup() {
        conflictPopupOpen = false
    }

    function requestHeatingOn(gh) {
        if (gh.heatingOn)
            return
        if (gh.windowsPct > 0) {
            openConflictPopup("heating", gh, 0)
            return
        }
        gcs.setHeatingState(gh.id, true)
    }

    function requestWindowsChange(gh, newPct) {
        var clamped = Math.max(0, Math.min(100, newPct))
        if (clamped === gh.windowsPct)
            return
        if (gh.heatingOn && clamped > gh.windowsPct) {
            openConflictPopup("windows", gh, clamped)
            return
        }
        gcs.updatePctActuator(gh.id, "windowsPct", clamped)
    }

    function confirmPendingAction() {
        var action = pendingAction
        var ghId = pendingGhId
        var target = pendingTargetPct
        closeConflictPopup()
        if (action === "heating") {
            gcs.setHeatingState(ghId, true)
        } else if (action === "windows") {
            gcs.updatePctActuator(ghId, "windowsPct", target)
        }
    }

    // Fondo gris semitransparente a ventana completa + pop-up de confirmación térmica
    Rectangle {
        id: conflictBackdrop
        parent: typeof appShell !== "undefined" ? appShell : ctrlRoot
        anchors.fill: parent
        visible: ctrlRoot.conflictPopupOpen && !gcs.emergencyPopupOpen
        color: "#991E293B" // Tinte gris sobre toda la aplicación (ajusta el 99 para más o menos opacidad)
        z: 90
        focus: visible

        Keys.onEscapePressed: ctrlRoot.closeConflictPopup()

        Component.onDestruction: {
            visible = false
        }

        // Bloquea clics detrás del pop-up mientras el fondo está en gris
        MouseArea {
            anchors.fill: parent
        }

        Rectangle {
            id: conflictCard
            anchors.centerIn: parent
            width: Math.min(parent.width - 32, 410)
            height: conflictCardCol.implicitHeight + 32
            radius: 14
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1.5
            border.color: gcs.highContrast ? "#0F172A" : "#F59E0B"

            ColumnLayout {
                id: conflictCardCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        width: 34
                        height: 34
                        radius: 9
                        color: "#FEF3C7"
                        border.width: 1
                        border.color: "#FCD34D"
                        Text {
                            anchors.centerIn: parent
                            text: "⚠"
                            color: "#B45309"
                            font.pixelSize: 16
                            font.bold: true
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        Text {
                            text: ctrlRoot.pendingAction === "heating"
                                  ? rootWindow.tr("conflictTitleHeating")
                                  : rootWindow.tr("conflictTitleWindows")
                            color: "#0F172A"
                            font.pixelSize: 14
                            font.bold: true
                        }
                        Text {
                            text: ctrlRoot.pendingGhName
                            color: "#64748B"
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#E2E8F0"
                }

                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    color: "#334155"
                    font.pixelSize: 12
                    lineHeight: 1.25
                    text: ctrlRoot.pendingAction === "heating"
                          ? rootWindow.tr("conflictMsgHeating").replace("%1", ctrlRoot.pendingCurrentPct)
                          : rootWindow.tr("conflictMsgWindows").replace("%1", ctrlRoot.pendingCurrentPct).replace("%2", ctrlRoot.pendingTargetPct)
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        height: 32
                        width: cancelBtnTxt.implicitWidth + 28
                        radius: 8
                        color: "#F1F5F9"
                        border.width: 1
                        border.color: "#CBD5E1"
                        Text {
                            id: cancelBtnTxt
                            anchors.centerIn: parent
                            text: rootWindow.tr("cancel")
                            color: "#334155"
                            font.pixelSize: 11
                            font.bold: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ctrlRoot.closeConflictPopup()
                        }
                    }

                    Rectangle {
                        height: 32
                        width: confirmBtnTxt.implicitWidth + 28
                        radius: 8
                        color: "#B45309"
                        Text {
                            id: confirmBtnTxt
                            anchors.centerIn: parent
                            text: ctrlRoot.pendingAction === "heating" ? rootWindow.tr("turnOn") : rootWindow.tr("openAction")
                            color: "#FFFFFF"
                            font.pixelSize: 11
                            font.bold: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ctrlRoot.confirmPendingAction()
                        }
                    }
                }
            }
        }
    }

    // Deslizador táctil personalizado: 0% a la izquierda -> 100% a la derecha
    component PercentSlider: Item {
        id: pSlider
        property int pctValue: 0
        property bool deferUpdates: false
        property int draftPct: pctValue
        signal pctChanged(int newPct)

        onPctValueChanged: {
            if (!pSliderMouse.pressed) {
                draftPct = pctValue
            }
        }

        implicitHeight: 24
        Layout.fillWidth: true
        Layout.preferredHeight: 24

        property int displayPct: (pSliderMouse.pressed && deferUpdates) ? draftPct : pctValue
        property real ratio: Math.max(0.0, Math.min(1.0, displayPct / 100.0))
        property real knobSize: 18
        property real travelWidth: Math.max(1, width - knobSize)

        function updateFromX(mouseX) {
            var clamped = Math.max(0, Math.min(travelWidth, mouseX - knobSize * 0.5))
            var rawPct = (clamped / travelWidth) * 100.0
            var stepped = Math.round(rawPct / 5.0) * 5
            stepped = Math.max(0, Math.min(100, stepped))
            if (deferUpdates) {
                draftPct = stepped
            } else if (stepped !== pctValue) {
                draftPct = stepped
                pctChanged(stepped)
            }
        }

        // Pista base (0% izquierda -> 100% derecha)
        Rectangle {
            id: trackBg
            anchors.verticalCenter: parent.verticalCenter
            x: pSlider.knobSize * 0.5
            width: pSlider.travelWidth
            height: 8
            radius: 4
            color: "#E2E8F0"
            border.width: 1
            border.color: "#CBD5E1"

            // Relleno verde que crece desde 0% (izquierda) hacia la derecha
            Rectangle {
                x: 0
                y: 0
                width: parent.width * pSlider.ratio
                height: parent.height
                radius: 4
                color: pSlider.displayPct > 0 ? "#059669" : "#94A3B8"
            }
        }

        // Círculo deslizable: en 0% queda a la izquierda y avanza hacia la derecha
        Rectangle {
            id: knobCircle
            width: pSlider.knobSize
            height: pSlider.knobSize
            radius: pSlider.knobSize * 0.5
            anchors.verticalCenter: parent.verticalCenter
            x: pSlider.ratio * pSlider.travelWidth
            color: pSliderMouse.pressed ? "#047857" : "#FFFFFF"
            border.width: 3
            border.color: pSlider.displayPct > 0 ? "#047857" : "#475569"

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: pSliderMouse.pressed ? "#FFFFFF" : (pSlider.displayPct > 0 ? "#047857" : "#64748B")
            }
        }

        MouseArea {
            id: pSliderMouse
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: function(mouse) { pSlider.updateFromX(mouse.x) }
            onPositionChanged: function(mouse) {
                if (pressed) pSlider.updateFromX(mouse.x)
            }
            onReleased: {
                if (pSlider.deferUpdates) {
                    var target = pSlider.draftPct
                    pSlider.draftPct = pSlider.pctValue
                    if (target !== pSlider.pctValue) {
                        pSlider.pctChanged(target)
                    }
                }
            }
            onCanceled: {
                pSlider.draftPct = pSlider.pctValue
            }
        }
    }

    ColumnLayout {
        id: ctrlCol
        width: parent.width
        spacing: 8

        // Cabecera
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 12
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12

                Column {
                    Layout.fillWidth: true
                    Text { text: rootWindow.tr("controlTitle"); color: "#0F172A"; font.pixelSize: 15; font.bold: true }
                }

                Rectangle {
                    height: 28; width: backCtrlTxt.implicitWidth + 18; radius: 8
                    color: "#F1F5F9"
                    Text { id: backCtrlTxt; anchors.centerIn: parent; text: rootWindow.tr("backHome"); color: "#1E293B"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.navigateTo("nexo") }
                }
            }
        }

        // 3 Tarjetas de Control Manual lado a lado
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Repeater {
                model: 3
                delegate: Rectangle {
                    property var gh: gcs.greenhouses[index]
                    property bool b1Blocked: gcs.waterCutActive || gh.pumpB1Status !== "OK"
                    property bool b1Active: gh.pumpB1On && !b1Blocked

                    Layout.fillWidth: true
                    Layout.preferredHeight: mCardCol.implicitHeight
                    radius: 12
                    color: "#FFFFFF"
                    border.width: gcs.highContrast ? 2 : 1
                    border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"
                    clip: true

                    ColumnLayout {
                        id: mCardCol
                        width: parent.width
                        spacing: 0

                        // Cabecera del invernadero + badge temperatura
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            color: "#ECFDF5"
                            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#D1FAE5" }

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
                                Column {
                                    Layout.fillWidth: true
                                    Text { text: rootWindow.tr(gh.name); color: "#0F172A"; font.pixelSize: 13; font.bold: true }
                                    Text { text: gh.cropSummary; color: "#475569"; font.pixelSize: 9; elide: Text.ElideRight; width: parent.width }
                                }
                                Rectangle {
                                    height: 24; width: cTempTxt.implicitWidth + 14; radius: 7
                                    color: "#047857"
                                    Text { id: cTempTxt; anchors.centerIn: parent; text: gcs.fmtTemp(gh.tempIntC); color: "#FFFFFF"; font.pixelSize: 12; font.bold: true }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.margins: 8
                            spacing: 6

                            // GRUPO 1: BOMBAS B1 Y B2
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: g1Col.implicitHeight + 12
                                radius: 9; color: "#FFFFFF"; border.width: 1; border.color: "#CBD5E1"

                                ColumnLayout {
                                    id: g1Col
                                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                                    anchors.margins: 6; spacing: 5

                                    // Bomba B1
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle { width: 7; height: 7; radius: 4; color: b1Blocked ? "#DC2626" : (b1Active ? "#10B981" : "#94A3B8") }
                                        Text {
                                            text: rootWindow.tr("pumpB1") + " (" + (gcs.waterCutActive ? rootWindow.tr("blockedRF69") : (b1Active ? rootWindow.tr("stateOn") : (gh.pumpB1Status === "OK" ? rootWindow.tr("stateOff") : gh.pumpB1Status))) + ")"
                                            color: b1Blocked ? "#B91C1C" : "#0F172A"
                                            font.pixelSize: 10; font.bold: true
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        // Pill ON
                                        Rectangle {
                                            height: 22; width: 44; radius: 6
                                            opacity: b1Blocked ? 0.45 : 1.0
                                            color: b1Active ? "#ECFDF5" : "#F8FAFC"
                                            border.width: 1; border.color: b1Active ? "#059669" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (b1Active ? "◉ " : "○ ") + "ON"; color: b1Active ? "#065F46" : "#64748B"; font.pixelSize: 10; font.bold: true }
                                            MouseArea { anchors.fill: parent; enabled: !b1Blocked; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setPumpState(gh.id, 1, true) }
                                        }
                                        // Pill OFF
                                        Rectangle {
                                            height: 22; width: 46; radius: 6
                                            color: !b1Active ? "#E2E8F0" : "#F8FAFC"
                                            border.width: 1; border.color: !b1Active ? "#94A3B8" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (!b1Active ? "◉ " : "○ ") + "OFF"; color: !b1Active ? "#334155" : "#64748B"; font.pixelSize: 10; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setPumpState(gh.id, 1, false) }
                                        }
                                    }

                                    Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                                    // Bomba B2
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle { width: 7; height: 7; radius: 4; color: gh.pumpB2On ? "#10B981" : "#94A3B8" }
                                        Text {
                                            text: rootWindow.tr("pumpB2") + " (" + (gh.pumpB2On ? rootWindow.tr("stateOn") : rootWindow.tr("stateOff")) + ")"
                                            color: "#0F172A"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true
                                        }
                                        Rectangle {
                                            height: 22; width: 44; radius: 6
                                            color: gh.pumpB2On ? "#ECFDF5" : "#F8FAFC"
                                            border.width: 1; border.color: gh.pumpB2On ? "#059669" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (gh.pumpB2On ? "◉ " : "○ ") + "ON"; color: gh.pumpB2On ? "#065F46" : "#64748B"; font.pixelSize: 10; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setPumpState(gh.id, 2, true) }
                                        }
                                        Rectangle {
                                            height: 22; width: 46; radius: 6
                                            color: !gh.pumpB2On ? "#E2E8F0" : "#F8FAFC"
                                            border.width: 1; border.color: !gh.pumpB2On ? "#94A3B8" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (!gh.pumpB2On ? "◉ " : "○ ") + "OFF"; color: !gh.pumpB2On ? "#334155" : "#64748B"; font.pixelSize: 10; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setPumpState(gh.id, 2, false) }
                                        }
                                    }
                                }
                            }

                            // GRUPO 2: VÁLVULAS V1 Y V2
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: g2Col.implicitHeight + 12
                                radius: 9; color: "#FFFFFF"; border.width: 1; border.color: "#CBD5E1"

                                ColumnLayout {
                                    id: g2Col
                                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                                    anchors.margins: 6; spacing: 5

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle { width: 7; height: 7; radius: 4; color: gh.valveV1Open ? "#10B981" : "#94A3B8" }
                                        Text { text: rootWindow.tr("valveV1") + " (" + (gh.valveV1Open ? rootWindow.tr("openSingle") : rootWindow.tr("closedSingle")) + ")"; color: "#0F172A"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                                        Rectangle {
                                            height: 22; width: 62; radius: 6
                                            color: gh.valveV1Open ? "#ECFDF5" : "#F8FAFC"
                                            border.width: 1; border.color: gh.valveV1Open ? "#059669" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (gh.valveV1Open ? "◉ " : "○ ") + rootWindow.tr("openSingle"); color: gh.valveV1Open ? "#065F46" : "#64748B"; font.pixelSize: 9; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setValveState(gh.id, 1, true) }
                                        }
                                        Rectangle {
                                            height: 22; width: 64; radius: 6
                                            color: !gh.valveV1Open ? "#E2E8F0" : "#F8FAFC"
                                            border.width: 1; border.color: !gh.valveV1Open ? "#94A3B8" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (!gh.valveV1Open ? "◉ " : "○ ") + rootWindow.tr("closedSingle"); color: !gh.valveV1Open ? "#334155" : "#64748B"; font.pixelSize: 9; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setValveState(gh.id, 1, false) }
                                        }
                                    }

                                    Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle { width: 7; height: 7; radius: 4; color: gh.valveV2Open ? "#10B981" : "#94A3B8" }
                                        Text { text: rootWindow.tr("valveV2") + " (" + (gh.valveV2Open ? rootWindow.tr("openSingle") : rootWindow.tr("closedSingle")) + ")"; color: "#0F172A"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                                        Rectangle {
                                            height: 22; width: 62; radius: 6
                                            color: gh.valveV2Open ? "#ECFDF5" : "#F8FAFC"
                                            border.width: 1; border.color: gh.valveV2Open ? "#059669" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (gh.valveV2Open ? "◉ " : "○ ") + rootWindow.tr("openSingle"); color: gh.valveV2Open ? "#065F46" : "#64748B"; font.pixelSize: 9; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setValveState(gh.id, 2, true) }
                                        }
                                        Rectangle {
                                            height: 22; width: 64; radius: 6
                                            color: !gh.valveV2Open ? "#E2E8F0" : "#F8FAFC"
                                            border.width: 1; border.color: !gh.valveV2Open ? "#94A3B8" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (!gh.valveV2Open ? "◉ " : "○ ") + rootWindow.tr("closedSingle"); color: !gh.valveV2Open ? "#334155" : "#64748B"; font.pixelSize: 9; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setValveState(gh.id, 2, false) }
                                        }
                                    }
                                }
                            }

                            // GRUPO 3: VENTANAS CENITALES (0% izquierda -> 100% derecha)
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: g3Col.implicitHeight + 12
                                radius: 9; color: "#FFFFFF"; border.width: 1; border.color: "#CBD5E1"

                                ColumnLayout {
                                    id: g3Col
                                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                                    anchors.margins: 6; spacing: 3

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle { width: 7; height: 7; radius: 4; color: gh.windowsPct > 0 ? "#10B981" : "#94A3B8" }
                                        Text {
                                            text: rootWindow.tr("roofWindows") + " (" + (gh.windowsPct > 0 ? (rootWindow.tr("open") + " " + gh.windowsPct + "%") : (rootWindow.tr("closed") + " 0%")) + ")"
                                            color: "#0F172A"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true
                                        }
                                        Rectangle {
                                            height: 18; width: 38; radius: 5
                                            color: gh.windowsPct > 0 ? "#ECFDF5" : "#F1F5F9"
                                            border.width: 1; border.color: gh.windowsPct > 0 ? "#6EE7B7" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: gh.windowsPct + "%"; color: gh.windowsPct > 0 ? "#064E3B" : "#475569"; font.pixelSize: 10; font.bold: true }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: rootWindow.tr("close0")
                                            color: "#475569"; font.pixelSize: 9; font.bold: true
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ctrlRoot.requestWindowsChange(gh, gh.windowsPct - 10) }
                                        }
                                        Item { Layout.fillWidth: true }
                                        Text { text: "0% → 100%"; color: "#64748B"; font.pixelSize: 9; font.bold: true }
                                        Item { Layout.fillWidth: true }
                                        Text {
                                            text: rootWindow.tr("open100")
                                            color: "#475569"; font.pixelSize: 9; font.bold: true
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ctrlRoot.requestWindowsChange(gh, gh.windowsPct + 10) }
                                        }
                                    }

                                    PercentSlider {
                                        pctValue: gh.windowsPct
                                        deferUpdates: gh.heatingOn
                                        onPctChanged: function(newPct) {
                                            ctrlRoot.requestWindowsChange(gh, newPct)
                                        }
                                    }
                                }
                            }

                            // GRUPO 4: CALEFACCIÓN
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: g4Col.implicitHeight + 12
                                radius: 9; color: "#FFFFFF"; border.width: 1; border.color: "#CBD5E1"

                                ColumnLayout {
                                    id: g4Col
                                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                                    anchors.margins: 6; spacing: 3

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle { width: 7; height: 7; radius: 4; color: gh.heatingOn ? "#10B981" : "#94A3B8" }
                                        Text { text: rootWindow.tr("heating") + " (" + (gh.heatingOn ? rootWindow.tr("stateOn") : rootWindow.tr("stateOff")) + ")"; color: "#0F172A"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                                        Rectangle {
                                            height: 22; width: 44; radius: 6
                                            color: gh.heatingOn ? "#ECFDF5" : "#F8FAFC"
                                            border.width: 1; border.color: gh.heatingOn ? "#059669" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (gh.heatingOn ? "◉ " : "○ ") + "ON"; color: gh.heatingOn ? "#065F46" : "#64748B"; font.pixelSize: 10; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ctrlRoot.requestHeatingOn(gh) }
                                        }
                                        Rectangle {
                                            height: 22; width: 46; radius: 6
                                            color: !gh.heatingOn ? "#E2E8F0" : "#F8FAFC"
                                            border.width: 1; border.color: !gh.heatingOn ? "#94A3B8" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: (!gh.heatingOn ? "◉ " : "○ ") + "OFF"; color: !gh.heatingOn ? "#334155" : "#64748B"; font.pixelSize: 10; font.bold: true }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.setHeatingState(gh.id, false) }
                                        }
                                    }

                                    Text {
                                        text: "(" + rootWindow.tr("windows") + ": " + (gh.windowsPct > 0 ? (rootWindow.tr("open") + " " + gh.windowsPct + "%") : (rootWindow.tr("closed") + " 0%")) + ")"
                                        color: "#64748B"; font.pixelSize: 9
                                    }
                                }
                            }

                            // GRUPO 5: MALLAS DE SOMBREO (0% izquierda -> 100% derecha)
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: g5Col.implicitHeight + 12
                                radius: 9; color: "#FFFFFF"; border.width: 1; border.color: "#CBD5E1"

                                ColumnLayout {
                                    id: g5Col
                                    anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                                    anchors.margins: 6; spacing: 3

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Rectangle { width: 7; height: 7; radius: 4; color: gh.screensPct > 0 ? "#10B981" : "#94A3B8" }
                                        Text {
                                            text: rootWindow.tr("shadeScreens") + " (" + (gh.screensPct > 0 ? (rootWindow.tr("deployed") + " " + gh.screensPct + "%") : (rootWindow.tr("retracted") + " 0%")) + ")"
                                            color: "#0F172A"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true
                                        }
                                        Rectangle {
                                            height: 18; width: 38; radius: 5
                                            color: gh.screensPct > 0 ? "#ECFDF5" : "#F1F5F9"
                                            border.width: 1; border.color: gh.screensPct > 0 ? "#6EE7B7" : "#CBD5E1"
                                            Text { anchors.centerIn: parent; text: gh.screensPct + "%"; color: gh.screensPct > 0 ? "#064E3B" : "#475569"; font.pixelSize: 10; font.bold: true }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: rootWindow.tr("retract0")
                                            color: "#475569"; font.pixelSize: 9; font.bold: true
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.updatePctActuator(gh.id, "screensPct", gh.screensPct - 10) }
                                        }
                                        Item { Layout.fillWidth: true }
                                        Text { text: "0% → 100%"; color: "#64748B"; font.pixelSize: 9; font.bold: true }
                                        Item { Layout.fillWidth: true }
                                        Text {
                                            text: rootWindow.tr("deploy100")
                                            color: "#475569"; font.pixelSize: 9; font.bold: true
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.updatePctActuator(gh.id, "screensPct", gh.screensPct + 10) }
                                        }
                                    }

                                    PercentSlider {
                                        pctValue: gh.screensPct
                                        onPctChanged: function(newPct) {
                                            gcs.updatePctActuator(gh.id, "screensPct", newPct)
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
}