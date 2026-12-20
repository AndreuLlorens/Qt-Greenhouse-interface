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
                                        text: emergencyBackdrop.isCritical ? "Fallo crítico" : "Alerta preventiva"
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
                                        text: gcs.activeEmergency.attended ? "En atención" : "Activa"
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
                        Text { text: "Interfaz bloqueada hasta confirmar lectura o cerrar este aviso"; color: "#64748B"; font.pixelSize: 10; font.bold: true; Layout.fillWidth: true }
                        Text { text: (gcs.activeEmergency.date || "") + " " + (gcs.activeEmergency.time || ""); color: "#334155"; font.pixelSize: 11; font.bold: true; font.family: "Consolas" }
                    }

                    // Motivo del Error
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: reasonCol.implicitHeight + 16; radius: 10
                        color: emergencyBackdrop.isCritical ? "#FEF2F2" : "#FFFBEB"
                        border.width: 1; border.color: emergencyBackdrop.isCritical ? "#FECACA" : "#FCD34D"
                        Column {
                            id: reasonCol; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; spacing: 2
                            Text { text: "Motivo del error "; color: emergencyBackdrop.isCritical ? "#B91C1C" : "#92400E"; font.pixelSize: 9; font.bold: true }
                            Text { text: gcs.activeEmergency.reason || ""; color: "#0F172A"; font.pixelSize: 12; font.bold: true; wrapMode: Text.WordWrap; width: parent.width }
                        }
                    }

                    // Causa Principal Detectada
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: causeCol.implicitHeight + 16; radius: 10
                        color: "#F8FAFC"; border.width: 1; border.color: "#E2E8F0"
                        Column {
                            id: causeCol; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; spacing: 2
                            Text { text: "Causa principal detectada"; color: "#475569"; font.pixelSize: 9; font.bold: true }
                            Text { text: gcs.activeEmergency.rootCause || ""; color: "#1E293B"; font.pixelSize: 12; wrapMode: Text.WordWrap; width: parent.width }
                        }
                    }

                    // Recomendación Operativa
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: recCol.implicitHeight + 16; radius: 10
                        color: "#ECFDF5"; border.width: 1; border.color: "#6EE7B7"
                        Column {
                            id: recCol; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 8; spacing: 2
                            Text { text: "! Recomendación del sistema "; color: "#065F46"; font.pixelSize: 9; font.bold: true }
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
                            Text { id: attTxt; anchors.centerIn: parent; text: "Marcar En Atención"; color: "#020617"; font.pixelSize: 11; font.bold: true }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.markEmergencyAttended() }
                        }

                        Rectangle {
                            height: 36; width: okEpTxt.implicitWidth + 22; radius: 10
                            color: "#0F172A"
                            Text { id: okEpTxt; anchors.centerIn: parent; text: "Entendido / Cerrar Aviso"; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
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
                                    text: "Configuración global"
                                    font.pixelSize: 15
                                    font.bold: true
                                    color: "#FFFFFF"
                                }
                                Text {
                                    text: "Preferencias de visualización, unidades y alertas"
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
                                    text: "Unidades de temperatura"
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
                                        text: "Volumen de alarmas acústicas"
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
                                        height: 32; width: 112; radius: 9
                                        color: testSndMouse.containsMouse ? "#1E293B" : "#0F172A"
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Probar sonido"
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
                                            text: "Modo alto contraste"
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: "#1E293B"
                                        }
                                        Text {
                                            text: "Refuerza bordes y contraste bajo luz solar directa"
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
                                            text: "Notificaciones emergentes"
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: "#1E293B"
                                        }
                                        Text {
                                            text: "Muestra avisos en pantalla ante acciones o cambios"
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
                                height: 36; width: 124; radius: 10
                                color: doneSetMouse.containsMouse ? "#065F46" : "#047857"
                                Text {
                                    anchors.centerIn: parent
                                    text: "Listo"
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
    // 3. MODAL INICIAR SESIÓN
    // =========================================================================
    Rectangle {
        visible: mainWindow.loginModalOpen
        anchors.fill: parent
        color: "#E60F172A"
        MouseArea { anchors.fill: parent }

        Rectangle {
            anchors.centerIn: parent
            width: 410; height: loginCol.implicitHeight + 32; radius: 16
            color: "#FFFFFF"

            ColumnLayout {
                id: loginCol
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                anchors.margins: 16; spacing: 10

                Text { text: "Iniciar Sesión — UPV DSIC"; font.pixelSize: 16; font.bold: true; color: "#0F172A" }
                Text { text: "Seleccione su perfil de acceso autorizado"; font.pixelSize: 11; color: "#64748B" }

                Repeater {
                    model: gcs.users
                    delegate: Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 46; radius: 10
                        color: "#F8FAFC"; border.width: 1; border.color: "#CBD5E1"
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12
                            Rectangle {
                                width: 30; height: 30; radius: 15; color: "#047857"
                                Text { anchors.centerIn: parent; text: modelData.avatar; color: "#FFFFFF"; font.bold: true }
                            }
                            Column {
                                Layout.fillWidth: true
                                Text { text: modelData.name; font.pixelSize: 12; font.bold: true; color: "#0F172A" }
                                Text { text: modelData.role; font.pixelSize: 10; color: "#64748B" }
                            }
                            Text { text: "Entrar →"; color: "#047857"; font.pixelSize: 11; font.bold: true }
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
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

    // =========================================================================
    // 4. MODAL REGISTRAR NUEVO USUARIO (SOLO ADMIN)
    // =========================================================================
    Rectangle {
        visible: mainWindow.registerUserModalOpen
        anchors.fill: parent
        color: "#B30F172A"
        MouseArea { anchors.fill: parent }

        Rectangle {
            anchors.centerIn: parent
            width: 400; height: regUserCol.implicitHeight + 32; radius: 16
            color: "#FFFFFF"

            ColumnLayout {
                id: regUserCol
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                anchors.margins: 16; spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Registrar Nuevo Usuario (Admin)"; font.pixelSize: 15; font.bold: true; color: "#0F172A"; Layout.fillWidth: true }
                    Text {
                        text: "✕"; font.bold: true; color: "#64748B"
                        MouseArea { anchors.fill: parent; onClicked: mainWindow.registerUserModalOpen = false }
                    }
                }

                TextField {
                    id: regNameInput
                    Layout.fillWidth: true
                    placeholderText: "Nombre completo (Ej. María Gómez)"
                }

                ComboBox {
                    id: regRoleCombo
                    Layout.fillWidth: true
                    model: ["Agricultor", "Técnica", "Administrador"]
                }

                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.fillWidth: true }
                    Button { text: "Cancelar"; onClicked: mainWindow.registerUserModalOpen = false }
                    Button {
                        text: "Registrar Usuario"
                        onClicked: {
                            if (regNameInput.text.trim() !== "") {
                                gcs.registerUser(regNameInput.text, regRoleCombo.currentText)
                                regNameInput.text = ""
                                mainWindow.registerUserModalOpen = false
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 5. MODAL CREAR / EDITAR PERFIL DE CULTIVO (VALIDACIÓN RF-71)
    // =========================================================================
    Rectangle {
        id: profileModalWrapper
        visible: mainWindow.profileModalOpen
        anchors.fill: parent
        color: "#B30F172A"
        MouseArea { anchors.fill: parent }

        onVisibleChanged: {
            if (visible) {
                var p = mainWindow.editingProfile
                pfName.text = p ? p.name : ""
                pfRad.text = p ? String(p.rad) : "750"
                pfFrost.text = p ? String(p.frost) : "2"
                pfTmin.text = p ? String(p.tmin) : "12"
                pfToptMin.text = p ? String(p.toptmin) : "18"
                pfToptMax.text = p ? String(p.toptmax) : "26"
                pfTmax.text = p ? String(p.tmax) : "34"
                pfSmin.text = p ? String(p.smin) : "55"
                pfSmax.text = p ? String(p.smax) : "80"
                pfAgro.text = p ? p.agro : ""
            }
        }

        property string validationError: gcs.validateCropProfile(
            Number(pfFrost.text), Number(pfTmin.text),
            Number(pfToptMin.text), Number(pfToptMax.text), Number(pfTmax.text),
            Number(pfSmin.text), Number(pfSmax.text)
        )

        Rectangle {
            anchors.centerIn: parent
            width: 520; height: pfCol.implicitHeight + 32; radius: 16
            color: "#FFFFFF"

            ColumnLayout {
                id: pfCol
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                anchors.margins: 16; spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: mainWindow.editingProfile ? ("Editar Perfil: " + mainWindow.editingProfile.name) : "Nuevo Perfil de Cultivo"
                        font.pixelSize: 15; font.bold: true; color: "#0F172A"; Layout.fillWidth: true
                    }
                    Text {
                        text: "✕"; font.bold: true; color: "#64748B"
                        MouseArea { anchors.fill: parent; onClicked: mainWindow.profileModalOpen = false }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    TextField { id: pfName; Layout.fillWidth: true; placeholderText: "Nombre del perfil (Ej. Pimiento California)" }
                    TextField { id: pfRad; Layout.preferredWidth: 140; placeholderText: "Radiación W/m²" }
                }

                Text { text: "Rangos de Temperatura (°C) — Coherencia RF-71"; font.pixelSize: 11; font.bold: true; color: "#334155" }
                RowLayout {
                    Layout.fillWidth: true; spacing: 6
                    Column { Layout.fillWidth: true; Text { text: "Helada"; font.pixelSize: 9; color: "#B91C1C"; font.bold: true } TextField { id: pfFrost; width: parent.width } }
                    Column { Layout.fillWidth: true; Text { text: "Tª Mín"; font.pixelSize: 9; color: "#475569"; font.bold: true } TextField { id: pfTmin; width: parent.width } }
                    Column { Layout.fillWidth: true; Text { text: "Ópt. Mín"; font.pixelSize: 9; color: "#047857"; font.bold: true } TextField { id: pfToptMin; width: parent.width } }
                    Column { Layout.fillWidth: true; Text { text: "Ópt. Máx"; font.pixelSize: 9; color: "#047857"; font.bold: true } TextField { id: pfToptMax; width: parent.width } }
                    Column { Layout.fillWidth: true; Text { text: "Tª Máx"; font.pixelSize: 9; color: "#B45309"; font.bold: true } TextField { id: pfTmax; width: parent.width } }
                }

                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    Column { Layout.fillWidth: true; Text { text: "Humedad Suelo Mín (%)"; font.pixelSize: 10; font.bold: true } TextField { id: pfSmin; width: parent.width } }
                    Column { Layout.fillWidth: true; Text { text: "Humedad Suelo Máx (%)"; font.pixelSize: 10; font.bold: true } TextField { id: pfSmax; width: parent.width } }
                }

                TextField { id: pfAgro; Layout.fillWidth: true; placeholderText: "Nota agronómica" }

                Rectangle {
                    visible: profileModalWrapper.validationError !== ""
                    Layout.fillWidth: true; Layout.preferredHeight: errPfTxt.implicitHeight + 12; radius: 8
                    color: "#FEF2F2"; border.width: 1; border.color: "#F87171"
                    Text {
                        id: errPfTxt
                        anchors.fill: parent; anchors.margins: 6
                        text: profileModalWrapper.validationError
                        color: "#991B1B"; font.pixelSize: 10; font.bold: true; wrapMode: Text.WordWrap
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.fillWidth: true }
                    Button { text: "Cancelar"; onClicked: mainWindow.profileModalOpen = false }
                    Button {
                        text: "Guardar Perfil"
                        enabled: profileModalWrapper.validationError === "" && pfName.text.trim() !== ""
                        onClicked: {
                            gcs.saveCropProfile(
                                mainWindow.editingProfile ? mainWindow.editingProfile.id : "",
                                pfName.text,
                                Number(pfFrost.text), Number(pfTmin.text),
                                Number(pfToptMin.text), Number(pfToptMax.text), Number(pfTmax.text),
                                Number(pfSmin.text), Number(pfSmax.text), Number(pfRad.text),
                                pfAgro.text
                            )
                            mainWindow.profileModalOpen = false
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 6. MODAL REGISTRAR NUEVA COSECHA
    // =========================================================================
    Rectangle {
        visible: mainWindow.harvestModalOpen
        anchors.fill: parent
        color: "#B30F172A"
        MouseArea { anchors.fill: parent }

        Rectangle {
            anchors.centerIn: parent
            width: 440; height: hvCol.implicitHeight + 32; radius: 16
            color: "#FFFFFF"

            ColumnLayout {
                id: hvCol
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                anchors.margins: 16; spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text { text: "Registrar Nueva Cosecha"; font.pixelSize: 15; font.bold: true; color: "#0F172A"; Layout.fillWidth: true }
                    Text { text: "✕"; font.bold: true; color: "#64748B"; MouseArea { anchors.fill: parent; onClicked: mainWindow.harvestModalOpen = false } }
                }

                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    ComboBox { id: hvGhCombo; Layout.fillWidth: true; model: ["Invernadero 1", "Invernadero 2", "Invernadero 3"] }
                    ComboBox { id: hvSecCombo; Layout.fillWidth: true; model: ["Sector A", "Sector B", "Sector C"] }
                }

                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    TextField { id: hvCropInput; Layout.fillWidth: true; placeholderText: "Cultivo y variedad (Ej. Tomate Pera)" }
                    TextField { id: hvAreaInput; Layout.preferredWidth: 110; text: "500"; placeholderText: "m²" }
                }

                RowLayout {
                    Layout.fillWidth: true; spacing: 8
                    TextField { id: hvDateInput; Layout.fillWidth: true; text: "2026-06-15" }
                    TextField { id: hvEstInput; Layout.preferredWidth: 130; text: "4200"; placeholderText: "kg estimados" }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Item { Layout.fillWidth: true }
                    Button { text: "Cancelar"; onClicked: mainWindow.harvestModalOpen = false }
                    Button {
                        text: "Guardar Cosecha"
                        enabled: hvCropInput.text.trim() !== ""
                        onClicked: {
                            gcs.saveNewHarvest(
                                hvGhCombo.currentText, hvSecCombo.currentText,
                                hvCropInput.text, Number(hvAreaInput.text),
                                hvDateInput.text, Number(hvEstInput.text)
                            )
                            hvCropInput.text = ""
                            mainWindow.harvestModalOpen = false
                        }
                    }
                }
            }
        }
    }
}
