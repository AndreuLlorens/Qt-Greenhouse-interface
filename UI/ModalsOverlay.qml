import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: modalsRoot
    property var mainWindow

    // =========================================================================
    // 1. POP-UP BLOQUEANTE DE ERRORES Y ALERTAS (ROJO CRÍTICO / AMARILLO ALERTA)
    // =========================================================================
    Rectangle {
        id: emergencyBackdrop
        visible: gcs.emergencyPopupOpen && gcs.hasActiveEmergency
        anchors.fill: parent
        color: "#D9020617"
        z: 200

        MouseArea { anchors.fill: parent } // Bloquea clics detrás del modal

        property bool isCritical: gcs.hasActiveEmergency && gcs.activeEmergency.severity === "Crítica"

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width - 32, 650)
            height: epCol.implicitHeight
            radius: 16
            color: "#FFFFFF"
            border.width: 2
            border.color: emergencyBackdrop.isCritical ? "#DC2626" : "#F59E0B"
            clip: true

            ColumnLayout {
                id: epCol
                width: parent.width
                spacing: 0

                // Cabecera dinámica (Rojo fallo crítico / Amarillo alerta preventiva)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 62
                    color: emergencyBackdrop.isCritical ? "#DC2626" : "#F59E0B"

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 10

                        Rectangle {
                            width: 36; height: 36; radius: 10
                            color: "#33FFFFFF"
                            Text {
                                anchors.centerIn: parent; text: "⚠"
                                color: emergencyBackdrop.isCritical ? "#FFFFFF" : "#020617"
                                font.pixelSize: 18; font.bold: true
                            }
                        }

                        Column {
                            Layout.fillWidth: true; spacing: 4
                            Row {
                                spacing: 6
                                Rectangle {
                                    height: 18; width: lvlBadgeTxt.implicitWidth + 12; radius: 4
                                    color: emergencyBackdrop.isCritical ? "#FFFFFF" : "#020617"
                                    Text {
                                        id: lvlBadgeTxt; anchors.centerIn: parent
                                        text: emergencyBackdrop.isCritical ? rootWindow.tr("criticalFault") : rootWindow.tr("preventiveAlert")
                                        color: emergencyBackdrop.isCritical ? "#B91C1C" : "#FCD34D"
                                        font.pixelSize: 9; font.bold: true
                                    }
                                }
                                Rectangle {
                                    height: 18; width: epCodeTxt.implicitWidth + 12; radius: 4
                                    color: "#020617"
                                    Text {
                                        id: epCodeTxt; anchors.centerIn: parent
                                        text: gcs.activeEmergency.code || "ERR-000"
                                        color: "#FCD34D"; font.pixelSize: 10; font.bold: true; font.family: "Consolas"
                                    }
                                }
                                Rectangle {
                                    height: 18; width: epStTxt.implicitWidth + 12; radius: 4
                                    color: "#4D000000"
                                    Text {
                                        id: epStTxt; anchors.centerIn: parent
                                        text: gcs.activeEmergency.attended ? rootWindow.tr("attendedStatus") : rootWindow.tr("activeStatus")
                                        color: "#FFFFFF"; font.pixelSize: 9; font.bold: true
                                    }
                                }
                            }
                            Text {
                                text: (gcs.activeEmergency.ghName || "") + " · " + (gcs.activeEmergency.sectorName || "") + " — " + (gcs.activeEmergency.type || "")
                                color: emergencyBackdrop.isCritical ? "#FFFFFF" : "#020617"
                                font.pixelSize: 14; font.bold: true
                                elide: Text.ElideRight; width: parent.width
                            }
                        }

                        // Botón cerrar X
                        Rectangle {
                            width: 34; height: 34; radius: 9
                            color: "#4D000000"
                            Text { anchors.centerIn: parent; text: "✕"; color: "#FFFFFF"; font.pixelSize: 14; font.bold: true }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.closeEmergencyPopup() }
                        }
                    }
                }

                // Cuerpo diagnóstico estructurado
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.margins: 16
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: rootWindow.tr("lockedNotice"); color: "#64748B"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                        Text { text: (gcs.activeEmergency.date || "") + " " + (gcs.activeEmergency.time || ""); color: "#334155"; font.pixelSize: 11; font.bold: true; font.family: "Consolas" }
                    }

                    // Motivo del Error
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: reasonCol.implicitHeight + 16; radius: 10
                        color: emergencyBackdrop.isCritical ? "#FEF2F2" : "#FFFBEB"
                        border.width: 1; border.color: emergencyBackdrop.isCritical ? "#FECACA" : "#FCD34D"
                        Column {
                            id: reasonCol; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; spacing: 2
                            Text { text: rootWindow.tr("errorReason"); color: emergencyBackdrop.isCritical ? "#B91C1C" : "#92400E"; font.pixelSize: 9; font.bold: true }
                            Text { text: gcs.activeEmergency.reason || ""; color: "#0F172A"; font.pixelSize: 12; font.bold: true; wrapMode: Text.WordWrap; width: parent.width }
                        }
                    }

                    // Causa Principal Detectada
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: causeCol.implicitHeight + 16; radius: 10
                        color: "#F8FAFC"; border.width: 1; border.color: "#E2E8F0"
                        Column {
                            id: causeCol; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; spacing: 2
                            Text { text: rootWindow.tr("rootCauseDetected"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                            Text { text: gcs.activeEmergency.rootCause || ""; color: "#1E293B"; font.pixelSize: 12; wrapMode: Text.WordWrap; width: parent.width }
                        }
                    }

                    // Recomendación Operativa
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: recCol.implicitHeight + 16; radius: 10
                        color: "#ECFDF5"; border.width: 1; border.color: "#6EE7B7"
                        Column {
                            id: recCol; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; spacing: 2
                            Text { text: rootWindow.tr("systemRecommendation"); color: "#065F46"; font.pixelSize: 9; font.bold: true }
                            Text { text: gcs.activeEmergency.recommendation || ""; color: "#064E3B"; font.pixelSize: 12; font.bold: true; wrapMode: Text.WordWrap; width: parent.width }
                        }
                    }

                    // Botones de acción rápida y cierre
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            visible: (gcs.activeEmergency.quickActionType || "") !== ""
                            height: 36; width: qaTxt.implicitWidth + 22; radius: 10
                            color: "#047857"
                            Text { id: qaTxt; anchors.centerIn: parent; text: gcs.activeEmergency.quickActionLabel || ""; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                            MouseArea {
                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: gcs.executeEmergencyQuickAction(gcs.activeEmergency.quickActionType)
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            height: 36; width: attTxt.implicitWidth + 20; radius: 10
                            color: "#FBBF24"
                            Text { id: attTxt; anchors.centerIn: parent; text: rootWindow.tr("markAttended"); color: "#020617"; font.pixelSize: 11; font.bold: true }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.markEmergencyAttended() }
                        }

                        Rectangle {
                            height: 36; width: okEpTxt.implicitWidth + 22; radius: 10
                            color: "#0F172A"
                            Text { id: okEpTxt; anchors.centerIn: parent; text: rootWindow.tr("understoodClose"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.closeEmergencyPopup() }
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 2. MODAL CONFIGURACIÓN GLOBAL
    // =========================================================================
    Rectangle {
        id: settingsBackdrop
        visible: mainWindow.settingsModalOpen
        anchors.fill: parent
        color: "#B30F172A"
        z: 120

        // Cierre al pulsar fuera de la tarjeta
        MouseArea {
            anchors.fill: parent
            onClicked: mainWindow.settingsModalOpen = false
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width - 32, 460)
            height: setMainCol.implicitHeight
            radius: 16
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#CBD5E1"
            clip: true

            // Evita que los clics dentro del modal cierren el fondo
            MouseArea { anchors.fill: parent }

            ColumnLayout {
                id: setMainCol
                width: parent.width
                spacing: 0

                // Cabecera oscura a juego con la barra superior global
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    color: "#0F172A"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        spacing: 10

                        Column {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: rootWindow.tr("globalSettings")
                                font.pixelSize: 15
                                font.bold: true
                                color: "#FFFFFF"
                            }
                            Text {
                                text: rootWindow.tr("globalSettingsSub")
                                font.pixelSize: 11
                                color: "#94A3B8"
                            }
                        }

                        // Botón táctil de cierre
                        Rectangle {
                            width: 32; height: 32; radius: 8
                            color: closeSetMouse.containsMouse ? "#334155" : "#1E293B"
                            Text {
                                anchors.centerIn: parent
                                text: "✕"
                                font.pixelSize: 13
                                font.bold: true
                                color: "#F8FAFC"
                            }
                            MouseArea {
                                id: closeSetMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mainWindow.settingsModalOpen = false
                            }
                        }
                    }
                }

                // Cuerpo de opciones agrupadas
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.margins: 16
                    spacing: 12

                    // 1. Bloque de unidades de temperatura
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: unitCol.implicitHeight + 20
                        radius: 12
                        color: "#F8FAFC"
                        border.width: gcs.highContrast ? 2 : 1
                        border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

                        ColumnLayout {
                            id: unitCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 10
                            spacing: 8

                            Text {
                                text: rootWindow.tr("tempUnits")
                                font.pixelSize: 12
                                font.bold: true
                                color: "#1E293B"
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                // Opción Celsius
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 38
                                    radius: 10
                                    property bool active: gcs.tempUnit === "C"
                                    color: active ? "#ECFDF5" : "#FFFFFF"
                                    border.width: active ? 2 : 1
                                    border.color: active ? "#047857" : (gcs.highContrast ? "#0F172A" : "#CBD5E1")

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 6
                                        Rectangle {
                                            width: 8; height: 8; radius: 4
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: parent.parent.active ? "#10B981" : "#94A3B8"
                                        }
                                        Text {
                                            text: "Celsius (°C)"
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: parent.parent.active ? "#064E3B" : "#334155"
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: gcs.setTempUnit("C")
                                    }
                                }

                                // Opción Fahrenheit
                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 38
                                    radius: 10
                                    property bool active: gcs.tempUnit === "F"
                                    color: active ? "#ECFDF5" : "#FFFFFF"
                                    border.width: active ? 2 : 1
                                    border.color: active ? "#047857" : (gcs.highContrast ? "#0F172A" : "#CBD5E1")

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 6
                                        Rectangle {
                                            width: 8; height: 8; radius: 4
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: parent.parent.active ? "#10B981" : "#94A3B8"
                                        }
                                        Text {
                                            text: "Fahrenheit (°F)"
                                            font.pixelSize: 11
                                            font.bold: true
                                            color: parent.parent.active ? "#064E3B" : "#334155"
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: gcs.setTempUnit("F")
                                    }
                                }
                            }
                        }
                    }

                    // 2. Bloque de volumen acústico con deslizador personalizado
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: volCol.implicitHeight + 20
                        radius: 12
                        color: "#F8FAFC"
                        border.width: gcs.highContrast ? 2 : 1
                        border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

                        ColumnLayout {
                            id: volCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 10
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: rootWindow.tr("alarmVolume")
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: "#1E293B"
                                    Layout.fillWidth: true
                                }
                                Rectangle {
                                    height: 22; width: volBadgeTxt.implicitWidth + 12; radius: 6
                                    color: "#ECFDF5"
                                    border.width: 1
                                    border.color: "#6EE7B7"
                                    Text {
                                        id: volBadgeTxt
                                        anchors.centerIn: parent
                                        text: gcs.alarmVolume + "%"
                                        font.pixelSize: 11
                                        font.bold: true
                                        color: "#065F46"
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Slider {
                                    id: volSlider
                                    Layout.fillWidth: true
                                    from: 15; to: 100; stepSize: 1
                                    value: gcs.alarmVolume
                                    onMoved: gcs.setAlarmVolume(Math.round(value))

                                    background: Rectangle {
                                        x: volSlider.leftPadding
                                        y: volSlider.topPadding + volSlider.availableHeight / 2 - height / 2
                                        implicitWidth: 200
                                        implicitHeight: 6
                                        width: volSlider.availableWidth
                                        height: implicitHeight
                                        radius: 3
                                        color: "#CBD5E1"

                                        Rectangle {
                                            width: volSlider.visualPosition * parent.width
                                            height: parent.height
                                            radius: 3
                                            color: "#047857"
                                        }
                                    }

                                    handle: Rectangle {
                                        x: volSlider.leftPadding + volSlider.visualPosition * (volSlider.availableWidth - width)
                                        y: volSlider.topPadding + volSlider.availableHeight / 2 - height / 2
                                        implicitWidth: 18
                                        implicitHeight: 18
                                        radius: 9
                                        color: "#FFFFFF"
                                        border.width: 2
                                        border.color: "#047857"
                                    }
                                }

                                Rectangle {
                                    height: 32; width: testSndTxt.implicitWidth + 24; radius: 9
                                    color: testSndMouse.containsMouse ? "#1E293B" : "#0F172A"
                                    Text {
                                        id: testSndTxt
                                        anchors.centerIn: parent
                                        text: rootWindow.tr("testSound")
                                        color: "#FFFFFF"
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: testSndMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: gcs.playAlarmSound("test")
                                    }
                                }
                            }
                        }
                    }

                    // 3. Bloque de interruptores visuales (Alto contraste y Notificaciones)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: swCol.implicitHeight + 16
                        radius: 12
                        color: "#F8FAFC"
                        border.width: gcs.highContrast ? 2 : 1
                        border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

                        ColumnLayout {
                            id: swCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 10
                            spacing: 10

                            // Interruptor: Modo alto contraste
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        text: rootWindow.tr("highContrastMode")
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: "#1E293B"
                                    }
                                    Text {
                                        text: rootWindow.tr("highContrastSub")
                                        font.pixelSize: 10
                                        color: "#64748B"
                                    }
                                }

                                Rectangle {
                                    width: 44; height: 24; radius: 12
                                    color: gcs.highContrast ? "#047857" : "#CBD5E1"
                                    Behavior on color { ColorAnimation { duration: 140 } }

                                    Rectangle {
                                        width: 18; height: 18; radius: 9
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: gcs.highContrast ? parent.width - width - 3 : 3
                                        color: "#FFFFFF"
                                        Behavior on x { NumberAnimation { duration: 140 } }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: gcs.setHighContrast(!gcs.highContrast)
                                    }
                                }
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                            // Interruptor: Notificaciones emergentes
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text {
                                        text: rootWindow.tr("popupNotifications")
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: "#1E293B"
                                    }
                                    Text {
                                        text: rootWindow.tr("popupNotificationsSub")
                                        font.pixelSize: 10
                                        color: "#64748B"
                                    }
                                }

                                Rectangle {
                                    width: 44; height: 24; radius: 12
                                    color: gcs.notificationsEnabled ? "#047857" : "#CBD5E1"
                                    Behavior on color { ColorAnimation { duration: 140 } }

                                    Rectangle {
                                        width: 18; height: 18; radius: 9
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: gcs.notificationsEnabled ? parent.width - width - 3 : 3
                                        color: "#FFFFFF"
                                        Behavior on x { NumberAnimation { duration: 140 } }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: gcs.setNotificationsEnabled(!gcs.notificationsEnabled)
                                    }
                                }
                            }
                        }
                    }

                    // Pie con botón táctil principal
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 2

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            height: 36; width: doneSetTxt.implicitWidth + 48; radius: 10
                            color: doneSetMouse.containsMouse ? "#065F46" : "#047857"
                            Text {
                                id: doneSetTxt
                                anchors.centerIn: parent
                                text: rootWindow.tr("done")
                                color: "#FFFFFF"
                                font.pixelSize: 12
                                font.bold: true
                            }
                            MouseArea {
                                id: doneSetMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mainWindow.settingsModalOpen = false
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
        // 3. MODAL REGISTRAR NUEVO USUARIO
        // =========================================================================
        Rectangle {
            id: registerBackdrop
            visible: mainWindow.registerUserModalOpen
            anchors.fill: parent
            color: "#B30F172A"
            z: 130

            property string selectedRole: "Agricultor"

            MouseArea {
                anchors.fill: parent
                onClicked: mainWindow.registerUserModalOpen = false
            }

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(parent.width - 32, 380)
                height: regCol.implicitHeight + 32
                radius: 16
                color: "#FFFFFF"
                border.width: gcs.highContrast ? 2 : 1
                border.color: gcs.highContrast ? "#0F172A" : "#CBD5E1"
                clip: true

                MouseArea { anchors.fill: parent }

                ColumnLayout {
                    id: regCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: rootWindow.tr("registerNewUser").replace("+ ", "")
                            color: "#0F172A"
                            font.pixelSize: 15
                            font.bold: true
                            Layout.fillWidth: true
                        }
                        Rectangle {
                            width: 28; height: 28; radius: 7
                            color: "#F1F5F9"
                            Text { anchors.centerIn: parent; text: "✕"; color: "#334155"; font.pixelSize: 12; font.bold: true }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mainWindow.registerUserModalOpen = false
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Text { text: rootWindow.tr("nameLabel"); color: "#334155"; font.pixelSize: 11; font.bold: true }
                        TextField {
                            id: newUserNameField
                            Layout.fillWidth: true
                            placeholderText: rootWindow.tr("namePlaceholder")
                            font.pixelSize: 12
                            placeholderTextColor: "#64748B"
                            color: "#0F172A"
                            selectionColor: "#A7F3D0"
                            selectedTextColor: "#064E3B"
                            font.bold: true
                            selectByMouse: true
                            background: Rectangle {
                                radius: 8
                                color: "#F8FAFC"
                                border.width: newUserNameField.activeFocus ? 2 : 1
                                border.color: newUserNameField.activeFocus ? "#047857" : "#CBD5E1"
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Text { text: rootWindow.tr("roleLabel"); color: "#334155"; font.pixelSize: 11; font.bold: true }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Repeater {
                                model: ["Agricultor", "Técnica", "Administrador"]
                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 32
                                    radius: 8
                                    property bool active: registerBackdrop.selectedRole === modelData
                                    color: active ? "#ECFDF5" : "#F8FAFC"
                                    border.width: active ? 2 : 1
                                    border.color: active ? "#047857" : "#CBD5E1"
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData
                                        color: active ? "#064E3B" : "#475569"
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: registerBackdrop.selectedRole = modelData
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Item { Layout.fillWidth: true }

                        Rectangle {
                            height: 34; width: cancelRegTxt.implicitWidth + 24; radius: 9
                            color: "#F1F5F9"
                            Text { id: cancelRegTxt; anchors.centerIn: parent; text: rootWindow.tr("cancel"); color: "#334155"; font.pixelSize: 11; font.bold: true }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: mainWindow.registerUserModalOpen = false
                            }
                        }

                        Rectangle {
                            height: 34; width: saveRegTxt.implicitWidth + 26; radius: 9
                            color: newUserNameField.text.trim().length > 0 ? "#047857" : "#94A3B8"
                            Text { id: saveRegTxt; anchors.centerIn: parent; text: rootWindow.tr("registerBtn"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                            MouseArea {
                                anchors.fill: parent
                                enabled: newUserNameField.text.trim().length > 0
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    gcs.registerUser(newUserNameField.text, registerBackdrop.selectedRole)
                                    newUserNameField.text = ""
                                    mainWindow.registerUserModalOpen = false
                                }
                            }
                        }
                    }
                }
            }
        }

        // =========================================================================
            // 4. MODAL INICIO DE SESIÓN (SELECCIÓN DE USUARIO)
            // =========================================================================
            Rectangle {
                id: loginBackdrop
                visible: mainWindow.loginModalOpen
                anchors.fill: parent
                color: "#D90F172A"
                z: 140

                MouseArea { anchors.fill: parent } // Bloquea la app hasta elegir usuario

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 32, 380)
                    height: loginCol.implicitHeight + 32
                    radius: 16
                    color: "#FFFFFF"
                    border.width: gcs.highContrast ? 2 : 1
                    border.color: gcs.highContrast ? "#0F172A" : "#CBD5E1"
                    clip: true

                    ColumnLayout {
                        id: loginCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: rootWindow.tr("switchProfile")
                                color: "#0F172A"
                                font.pixelSize: 16
                                font.bold: true
                            }
                            Text {
                                text: "UPV DSIC | GCS - " + rootWindow.tr("subtitle")
                                color: "#64748B"
                                font.pixelSize: 11
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: gcs.users
                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 46
                                    radius: 10
                                    color: loginItemMouse.containsMouse ? "#ECFDF5" : "#F8FAFC"
                                    border.width: 1
                                    border.color: loginItemMouse.containsMouse ? "#047857" : "#E2E8F0"

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Rectangle {
                                            width: 28; height: 28; radius: 14
                                            color: "#059669"
                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.avatar || modelData.name.charAt(0).toUpperCase()
                                                color: "#FFFFFF"
                                                font.pixelSize: 12
                                                font.bold: true
                                            }
                                        }

                                        Column {
                                            Layout.fillWidth: true
                                            Text {
                                                text: modelData.name
                                                color: "#0F172A"
                                                font.pixelSize: 12
                                                font.bold: true
                                            }
                                            Text {
                                                text: modelData.role
                                                color: "#64748B"
                                                font.pixelSize: 10
                                            }
                                        }

                                        Text {
                                            text: "›"
                                            color: "#047857"
                                            font.pixelSize: 18
                                            font.bold: true
                                        }
                                    }

                                    MouseArea {
                                        id: loginItemMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            gcs.switchUser(modelData.id)
                                            mainWindow.loginModalOpen = false
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // =========================================================================
                // 5. MODAL NUEVO / EDITAR PERFIL DE CULTIVO
                // =========================================================================
                Rectangle {
                    id: profileModalBackdrop
                    visible: mainWindow.profileModalOpen
                    anchors.fill: parent
                    color: "#B30F172A"
                    z: 150

                    onVisibleChanged: {
                        if (visible) {
                            var p = mainWindow.editingProfile
                            pfNameField.text = p ? (p.name || "") : ""
                            pfFrostField.text = p ? String(p.frost) : "2.0"
                            pfTminField.text = p ? String(p.tmin) : "12.0"
                            pfToptMinField.text = p ? String(p.toptmin) : "18.0"
                            pfToptMaxField.text = p ? String(p.toptmax) : "26.0"
                            pfTmaxField.text = p ? String(p.tmax) : "35.0"
                            pfSminField.text = p ? String(p.smin) : "55"
                            pfSmaxField.text = p ? String(p.smax) : "78"
                            pfRadField.text = p ? String(p.rad) : "750"
                            pfAgroField.text = p ? (p.agro || "") : ""
                        }
                    }

                    MouseArea { anchors.fill: parent; onClicked: mainWindow.profileModalOpen = false }

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width - 32, 460)
                        height: pfModalCol.implicitHeight + 32
                        radius: 16
                        color: "#FFFFFF"
                        border.width: gcs.highContrast ? 2 : 1
                        border.color: gcs.highContrast ? "#0F172A" : "#CBD5E1"
                        MouseArea { anchors.fill: parent }

                        ColumnLayout {
                            id: pfModalCol
                            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                            anchors.margins: 16
                            spacing: 8

                            Text {
                                text: mainWindow.editingProfile ? rootWindow.tr("editProfileTitle") : rootWindow.tr("newProfileTitle")
                                color: "#0F172A"; font.pixelSize: 15; font.bold: true
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                            TextField {
                                id: pfNameField
                                Layout.fillWidth: true; Layout.preferredHeight: 34
                                placeholderText: rootWindow.tr("profileNamePh")
                                placeholderTextColor: "#64748B"; color: "#0F172A"
                                font.pixelSize: 12; font.bold: true; selectByMouse: true
                                background: Rectangle { radius: 8; color: "#F8FAFC"; border.color: "#CBD5E1" }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 6
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("frostLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfFrostField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("tMinLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfTminField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("tOptMinLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfToptMinField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 6
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("tOptMaxLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfToptMaxField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("tMaxLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfTmaxField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("radLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfRadField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 6
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("soilMinLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfSminField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("soilMaxLabel") ; color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: pfSmaxField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                            }

                            TextField {
                                id: pfAgroField
                                Layout.fillWidth: true; Layout.preferredHeight: 34
                                placeholderText: rootWindow.tr("agroNotePh")
                                placeholderTextColor: "#64748B"; color: "#0F172A"
                                font.pixelSize: 11; selectByMouse: true
                                background: Rectangle { radius: 8; color: "#F8FAFC"; border.color: "#CBD5E1" }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8; Layout.topMargin: 4
                                Item { Layout.fillWidth: true }
                                Rectangle {
                                    height: 34; width: cancelPfTxt.implicitWidth + 24; radius: 9; color: "#F1F5F9"
                                    Text { id: cancelPfTxt; anchors.centerIn: parent; text: rootWindow.tr("cancel"); color: "#334155"; font.pixelSize: 11; font.bold: true }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: { mainWindow.profileModalOpen = false; mainWindow.editingProfile = null }
                                    }
                                }
                                Rectangle {
                                    height: 34; width: savePfTxt.implicitWidth + 28; radius: 9; color: "#047857"
                                    Text { id: savePfTxt; anchors.centerIn: parent; text: rootWindow.tr("saveBtn"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                                    MouseArea {
                                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            var pId = mainWindow.editingProfile ? mainWindow.editingProfile.id : ""
                                            gcs.saveCropProfile(
                                                pId,
                                                pfNameField.text,
                                                parseFloat(pfFrostField.text) || 2.0,
                                                parseFloat(pfTminField.text) || 12.0,
                                                parseFloat(pfToptMinField.text) || 18.0,
                                                parseFloat(pfToptMaxField.text) || 26.0,
                                                parseFloat(pfTmaxField.text) || 35.0,
                                                parseInt(pfSminField.text) || 55,
                                                parseInt(pfSmaxField.text) || 78,
                                                parseInt(pfRadField.text) || 750,
                                                pfAgroField.text
                                            )
                                            mainWindow.profileModalOpen = false
                                            mainWindow.editingProfile = null
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // =========================================================================
                // 6. MODAL NUEVA COSECHA
                // =========================================================================
                Rectangle {
                    id: harvestModalBackdrop
                    visible: mainWindow.harvestModalOpen
                    anchors.fill: parent
                    color: "#B30F172A"
                    z: 150

                    property string selectedGh: "Invernadero 1"
                    property string selectedSector: "Sector A"

                    MouseArea { anchors.fill: parent; onClicked: mainWindow.harvestModalOpen = false }

                    Rectangle {
                        anchors.centerIn: parent
                        width: Math.min(parent.width - 32, 420)
                        height: hvModalCol.implicitHeight + 32
                        radius: 16
                        color: "#FFFFFF"
                        border.width: gcs.highContrast ? 2 : 1
                        border.color: gcs.highContrast ? "#0F172A" : "#CBD5E1"
                        MouseArea { anchors.fill: parent }

                        ColumnLayout {
                            id: hvModalCol
                            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                            anchors.margins: 16
                            spacing: 10

                            Text {
                                text: rootWindow.tr("newHarvestTitle")
                                color: "#0F172A"; font.pixelSize: 15; font.bold: true
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 6
                                Repeater {
                                    model: ["Invernadero 1", "Invernadero 2", "Invernadero 3"]
                                    delegate: Rectangle {
                                        Layout.fillWidth: true; Layout.preferredHeight: 30; radius: 7
                                        property bool active: harvestModalBackdrop.selectedGh === modelData
                                        color: active ? "#ECFDF5" : "#F8FAFC"
                                        border.width: active ? 2 : 1
                                        border.color: active ? "#047857" : "#CBD5E1"
                                        Text { anchors.centerIn: parent; text: modelData; color: active ? "#064E3B" : "#475569"; font.pixelSize: 10; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: harvestModalBackdrop.selectedGh = modelData }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 6
                                Repeater {
                                    model: ["Sector A", "Sector B", "Sector C"]
                                    delegate: Rectangle {
                                        Layout.fillWidth: true; Layout.preferredHeight: 28; radius: 7
                                        property bool active: harvestModalBackdrop.selectedSector === modelData
                                        color: active ? "#ECFDF5" : "#F8FAFC"
                                        border.width: active ? 2 : 1
                                        border.color: active ? "#047857" : "#CBD5E1"
                                        Text { anchors.centerIn: parent; text: modelData; color: active ? "#064E3B" : "#475569"; font.pixelSize: 10; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: harvestModalBackdrop.selectedSector = modelData }
                                    }
                                }
                            }

                            TextField {
                                id: hvCropField
                                Layout.fillWidth: true; Layout.preferredHeight: 34
                                placeholderText: rootWindow.tr("cropPh")
                                placeholderTextColor: "#64748B"; color: "#0F172A"
                                font.pixelSize: 12; font.bold: true; selectByMouse: true
                                background: Rectangle { radius: 8; color: "#F8FAFC"; border.color: "#CBD5E1" }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 6
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("areaLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: hvAreaField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        text: "500"; color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: rootWindow.tr("estKgLabel"); color: "#475569"; font.pixelSize: 9; font.bold: true }
                                    TextField {
                                        id: hvEstField; Layout.fillWidth: true; Layout.preferredHeight: 32
                                        text: "4000"; color: "#0F172A"; font.pixelSize: 11; selectByMouse: true
                                        background: Rectangle { radius: 7; color: "#F8FAFC"; border.color: "#CBD5E1" }
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text {
                                        text: gcs.lang === "en" ? "Status" : "Estado"
                                        color: "#475569"
                                        font.pixelSize: 9
                                        font.bold: true
                                    }
                                    TextField {
                                        id: hvStateField
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 32
                                        text: "Planificada"
                                        placeholderText: gcs.lang === "en" ? "e.g. Planned, Growing..." : "Ej: Planificada, En crecimiento..."
                                        placeholderTextColor: "#64748B"
                                        color: "#0F172A"
                                        font.pixelSize: 11
                                        selectByMouse: true
                                        background: Rectangle {
                                            radius: 7
                                            color: "#F8FAFC"
                                            border.color: "#CBD5E1"
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true; spacing: 8; Layout.topMargin: 4
                                Item { Layout.fillWidth: true }
                                Rectangle {
                                    height: 34; width: cancelHvTxt.implicitWidth + 24; radius: 9; color: "#F1F5F9"
                                    Text { id: cancelHvTxt; anchors.centerIn: parent; text: rootWindow.tr("cancel"); color: "#334155"; font.pixelSize: 11; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: mainWindow.harvestModalOpen = false }
                                }
                                Rectangle {
                                    height: 34; width: saveHvTxt.implicitWidth + 28; radius: 9
                                    color: hvCropField.text.trim().length > 0 ? "#047857" : "#94A3B8"
                                    Text { id: saveHvTxt; anchors.centerIn: parent; text: rootWindow.tr("registerBtn"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                                    MouseArea {
                                        anchors.fill: parent
                                        enabled: hvCropField.text.trim().length > 0
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            gcs.saveNewHarvest(
                                                harvestModalBackdrop.selectedGh,
                                                harvestModalBackdrop.selectedSector,
                                                hvCropField.text.trim(),
                                                parseInt(hvAreaField.text) || 500,
                                                Qt.formatDate(new Date(), "yyyy-MM-dd"),
                                                parseInt(hvEstField.text) || 4000,
                                                hvStateField.text.trim()
                                            )
                                            hvCropField.text = ""
                                            hvStateField.text = "Planificada"
                                            mainWindow.harvestModalOpen = false
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // =========================================================================
                    // 7. MODAL CONFIRMACIÓN DE CIERRE DE SESIÓN
                    // =========================================================================
                    Rectangle {
                        id: logoutConfirmBackdrop
                        visible: mainWindow.logoutConfirmModalOpen
                        anchors.fill: parent
                        color: "#B30F172A"
                        z: 160

                        MouseArea {
                            anchors.fill: parent
                            onClicked: mainWindow.logoutConfirmModalOpen = false
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.min(parent.width - 32, 360)
                            height: loCol.implicitHeight + 32
                            radius: 16
                            color: "#FFFFFF"
                            border.width: gcs.highContrast ? 2 : 1
                            border.color: gcs.highContrast ? "#0F172A" : "#CBD5E1"

                            MouseArea { anchors.fill: parent }

                            ColumnLayout {
                                id: loCol
                                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                                anchors.margins: 16
                                spacing: 12

                                Text {
                                    text: rootWindow.tr("logoutConfirmTitle")
                                    color: "#0F172A"
                                    font.pixelSize: 15
                                    font.bold: true
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: "#E2E8F0" }

                                Text {
                                    text: rootWindow.tr("logoutConfirmMsg")
                                    color: "#334155"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    Layout.topMargin: 4
                                    Item { Layout.fillWidth: true }

                                    Rectangle {
                                        height: 34; width: cancelLoTxt.implicitWidth + 24; radius: 9
                                        color: "#F1F5F9"
                                        Text {
                                            id: cancelLoTxt
                                            anchors.centerIn: parent
                                            text: rootWindow.tr("cancel")
                                            color: "#334155"; font.pixelSize: 11; font.bold: true
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: mainWindow.logoutConfirmModalOpen = false
                                        }
                                    }

                                    Rectangle {
                                        height: 34; width: confirmLoTxt.implicitWidth + 24; radius: 9
                                        color: "#DC2626"
                                        Text {
                                            id: confirmLoTxt
                                            anchors.centerIn: parent
                                            text: rootWindow.tr("confirmLogoutBtn")
                                            color: "#FFFFFF"; font.pixelSize: 11; font.bold: true
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                mainWindow.logoutConfirmModalOpen = false
                                                mainWindow.loginModalOpen = true
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
}