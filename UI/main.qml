import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15

ApplicationWindow {
    id: rootWindow
    width: 1360
    height: 820
    minimumWidth: 960
    minimumHeight: 580
    visible: true
    title: "UPV DSIC | GCS - " + rootWindow.tr("subtitle")
    color: gcs.panelMode ? "#1E293B" : (gcs.highContrast ? "#FFFFFF" : "#F4F6F8")

    property bool userMenuOpen: false
    property var toastModel: ListModel {}

    // Estados de modales globales
    property bool settingsModalOpen: false
    property bool loginModalOpen: false
    property bool registerUserModalOpen: false
    property bool profileModalOpen: false
    property bool harvestModalOpen: false
    property var editingHarvest: null
    property var editingProfile: null
    property bool logoutConfirmModalOpen: false

    // Función reactiva para cambio de idioma instantáneo
    function tr(key) {
        var _ = gcs.lang
        return gcs.trText(key)
    }

    Connections {
        target: gcs
        function onToastRequested(message, toastType) {
            toastModel.append({ "msg": message, "kind": toastType })
            if (toastModel.count > 4)
                toastModel.remove(0)
        }
    }

    Timer {
        interval: 3600
        running: toastModel.count > 0
        repeat: true
        onTriggered: {
            if (toastModel.count > 0)
                toastModel.remove(0)
        }
    }

    // Marco exterior que permite alternar Vista Oficina / Simulador Panel 1024x600
    Rectangle {
        id: appShell
        anchors.centerIn: parent
        width: gcs.panelMode ? Math.min(parent.width - 16, 1024) : parent.width
        height: gcs.panelMode ? Math.min(parent.height - 16, 600) : parent.height
        color: gcs.highContrast ? "#FFFFFF" : "#F4F6F8"
        radius: gcs.panelMode ? 14 : 0
        border.width: gcs.panelMode ? 5 : 0
        border.color: "#0F172A"
        clip: true

        // Cierre de desplegables al hacer clic fuera
        MouseArea {
            anchors.fill: parent
            enabled: !gcs.emergencyPopupOpen
            onClicked: rootWindow.userMenuOpen = false
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            enabled: !gcs.emergencyPopupOpen
            opacity: gcs.emergencyPopupOpen ? 0.55 : 1.0

            // =================================================================
            // 1. BARRA SUPERIOR GLOBAL PERSISTENTE (#0F172A)
            // =================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                color: "#0F172A"
                z: 40

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: "#334155"
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: gcs.panelMode ? 6 : 12
                    anchors.rightMargin: gcs.panelMode ? 6 : 12
                    spacing: gcs.panelMode ? 4 : 8

                    // Marca + Título
                    Row {
                        spacing: 8
                        Layout.alignment: Qt.AlignVCenter

                        MouseArea {
                            width: brandRow.width
                            height: brandRow.height
                            cursorShape: Qt.PointingHandCursor
                            onClicked: gcs.navigateTo("nexo")

                            Row {
                                id: brandRow
                                spacing: 8
                                Rectangle {
                                    width: 32; height: 32; radius: 8
                                    color: "#059669"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "⌂"
                                        color: "#FFFFFF"
                                        font.pixelSize: 18
                                        font.bold: true
                                    }
                                }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    Row {
                                        spacing: 4
                                        Text { text: "UPV DSIC"; color: "#FFFFFF"; font.pixelSize: 13; font.bold: true }
                                        Text { text: "| GCS"; color: "#34D399"; font.pixelSize: 13; font.bold: true }
                                    }
                                    Text {
                                        text: rootWindow.tr("subtitle")
                                        color: "#CBD5E1"
                                        font.pixelSize: 10
                                    }
                                }
                            }
                        }

                        // Insignia de Estado Global
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            height: 22
                            width: statusRow.width + 16
                            radius: 11
                            color: {
                                if (!gcs.hasActiveEmergency) return "#047857"
                                return gcs.activeEmergency.severity === "Crítica" ? "#DC2626" : "#FBBF24"
                            }

                            Row {
                                id: statusRow
                                anchors.centerIn: parent
                                spacing: 5
                                Rectangle {
                                    width: 7; height: 7; radius: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: {
                                        if (!gcs.hasActiveEmergency) return "#6EE7B7"
                                        return gcs.activeEmergency.severity === "Crítica" ? "#FFFFFF" : "#020617"
                                    }
                                }
                                Text {
                                    text: {
                                        if (!gcs.hasActiveEmergency) return rootWindow.tr("statusRunning")
                                        return gcs.activeEmergency.severity === "Crítica"
                                               ? rootWindow.tr("statusEmergency")
                                               : rootWindow.tr("statusAlert")
                                    }
                                    color: (gcs.hasActiveEmergency && gcs.activeEmergency.severity !== "Crítica") ? "#020617" : "#FFFFFF"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // Navegación rápida 1-clic a las 6 vistas
                    Row {
                        spacing: 4
                        Layout.alignment: Qt.AlignVCenter

                        Repeater {
                            model: [
                                { key: "nexo", labelKey: "navNexo", icon: "⌂" },
                                { key: "supervision", labelKey: "navSupervision", icon: "▤" },
                                { key: "control", labelKey: "navControl", icon: "⚙" },
                                { key: "incidencias", labelKey: "navIncidents", icon: "⚠" },
                                { key: "historico", labelKey: "navHistory", icon: "◷" },
                                { key: "cultivos", labelKey: "navCrops", icon: "✿" }
                            ]
                            delegate: Rectangle {
                                property bool isActive: gcs.currentView === modelData.key
                                height: 28
                                width: navItemRow.width + (gcs.panelMode ? 8 : 16)
                                radius: 7
                                color: isActive ? "#047857" : (navMouse.containsMouse ? "#1E293B" : "transparent")

                                Row {
                                    id: navItemRow
                                    anchors.centerIn: parent
                                    spacing: gcs.panelMode ? 2 : 4
                                    Text {
                                        text: modelData.icon
                                        color: isActive ? "#FFFFFF" : "#CBD5E1"
                                        font.pixelSize: gcs.panelMode ? 10 : 11
                                    }
                                    Text {
                                        text: rootWindow.tr(modelData.labelKey)
                                        color: isActive ? "#FFFFFF" : "#E2E8F0"
                                        font.pixelSize: gcs.panelMode ? 10 : 11
                                        font.bold: true
                                    }
                                    // Contador de incidencias no resueltas
                                    Rectangle {
                                        visible: modelData.key === "incidencias" && gcs.unresolvedIncidentCount > 0
                                        width: 16; height: 16; radius: 8
                                        color: "#DC2626"
                                        Text {
                                            anchors.centerIn: parent
                                            text: gcs.unresolvedIncidentCount
                                            color: "#FFFFFF"
                                            font.pixelSize: 9
                                            font.bold: true
                                        }
                                    }
                                }

                                MouseArea {
                                    id: navMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        rootWindow.userMenuOpen = false
                                        gcs.navigateTo(modelData.key)
                                    }
                                }
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // Controles Globales Derechos
                    Row {
                        spacing: gcs.panelMode ? 3 : 6
                        Layout.alignment: Qt.AlignVCenter

                        // Botón Alerta Activa
                        Rectangle {
                            visible: gcs.hasActiveEmergency
                            height: 26
                            width: alertBtnRow.width + 14
                            radius: 7
                            color: gcs.hasActiveEmergency && gcs.activeEmergency.severity === "Crítica" ? "#DC2626" : "#FBBF24"
                            Row {
                                id: alertBtnRow
                                anchors.centerIn: parent
                                spacing: 4
                                Text {
                                    text: "⚠ " + rootWindow.tr("alertBtn")
                                    color: gcs.hasActiveEmergency && gcs.activeEmergency.severity === "Crítica" ? "#FFFFFF" : "#020617"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: gcs.openEmergencyPopup()
                            }
                        }

                        // Botón Panel 1024x600 / Vista Oficina
                        Rectangle {
                            height: 26
                            width: panelBtnText.width + 14
                            radius: 7
                            color: "#1E293B"
                            border.width: 1
                            border.color: "#475569"
                            Text {
                                id: panelBtnText
                                anchors.centerIn: parent
                                text: gcs.panelMode ? rootWindow.tr("officeView") : rootWindow.tr("panelView")
                                color: "#E2E8F0"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: gcs.togglePanelMode()
                            }
                        }

                        // Reloj en tiempo real
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            Text { text: gcs.clockTime; color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                            Text { text: gcs.clockDate; color: "#94A3B8"; font.pixelSize: 9 }
                        }

                        // Selector de idioma ES / EN
                        Row {
                            spacing: 2
                            anchors.verticalCenter: parent.verticalCenter
                            Repeater {
                                model: ["es", "en"]
                                delegate: Rectangle {
                                    width: 24; height: 24; radius: 6
                                    color: gcs.lang === modelData ? "#059669" : "#1E293B"
                                    border.width: 1
                                    border.color: gcs.lang === modelData ? "#34D399" : "#475569"
                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.toUpperCase()
                                        color: "#FFFFFF"
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: gcs.setLang(modelData)
                                    }
                                }
                            }
                        }

                        // Botón Configuración Global
                        Rectangle {
                            width: 26; height: 26; radius: 7
                            color: "#1E293B"
                            border.width: 1; border.color: "#475569"
                            Text {
                                anchors.centerIn: parent
                                text: "⚙"
                                color: "#E2E8F0"
                                font.pixelSize: 13
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: rootWindow.settingsModalOpen = true
                            }
                        }

                        // Perfil de Usuario
                        Rectangle {
                            height: 28
                            width: userBtnRow.width + (gcs.panelMode ? 8 : 14)
                            radius: 7
                            color: "#1E293B"
                            border.width: 1; border.color: "#475569"

                            Row {
                                id: userBtnRow
                                anchors.centerIn: parent
                                spacing: 6
                                Rectangle {
                                    width: 20; height: 20; radius: 10
                                    color: "#059669"
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        anchors.centerIn: parent
                                        text: gcs.currentUser.avatar || "A"
                                        color: "#FFFFFF"
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }
                                Column {
                                    Text {
                                        text: gcs.currentUser.name || "Antonio"
                                        color: "#FFFFFF"
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                    Text {
                                        text: rootWindow.tr(gcs.currentUser.role || "Agricultor")
                                        color: "#34D399"
                                        font.pixelSize: 9
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: rootWindow.userMenuOpen = !rootWindow.userMenuOpen
                            }
                        }
                    }
                }
            }

            // =================================================================
            // 2. ESCENARIO PRINCIPAL AUTOAJUSTADO AL VIEWPORT (SIN SCROLL)
            // =================================================================
            Item {
                id: fitStageWrap
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                Item {
                    id: fitStageInner
                    property real availW: Math.max(320, fitStageWrap.width - 20)
                    property real availH: Math.max(240, fitStageWrap.height - 16)
                    property real contentH: viewLoader.item ? Math.max(100, viewLoader.item.implicitHeight) : availH
                    property real fitScale: contentH > availH ? Math.max(0.55, availH / contentH) : 1.0

                    x: 10
                    y: 8
                    width: availW / fitScale
                    height: contentH
                    transformOrigin: Item.TopLeft
                    scale: fitScale

                    Loader {
                        id: viewLoader
                        width: parent.width
                        height: item ? item.implicitHeight : parent.height
                        source: {
                            switch (gcs.currentView) {
                            case "nexo": return "qrc:/NexoView.qml"
                            case "supervision": return "qrc:/SupervisionView.qml"
                            case "control": return "qrc:/ControlView.qml"
                            case "incidencias": return "qrc:/IncidentsView.qml"
                            case "historico": return "qrc:/HistoryView.qml"
                            case "cultivos": return "qrc:/CropsView.qml"
                            default: return "qrc:/NexoView.qml"
                            }
                        }
                    }
                }
            }
        }

        // Menú desplegable de perfiles de usuario
        Rectangle {
            visible: rootWindow.userMenuOpen && !gcs.emergencyPopupOpen
            anchors.top: parent.top
            anchors.topMargin: 54
            anchors.right: parent.right
            anchors.rightMargin: 12
            width: 245
            height: userDropCol.height + 16
            radius: 12
            color: "#FFFFFF"
            border.width: 1
            border.color: "#CBD5E1"
            z: 60

            Column {
                id: userDropCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 8
                spacing: 4

                Text {
                    text: rootWindow.tr("switchProfile")
                    color: "#64748B"
                    font.pixelSize: 10
                    font.bold: true
                }

                Rectangle { width: parent.width; height: 1; color: "#F1F5F9" }

                Repeater {
                    model: gcs.users
                    delegate: Rectangle {
                        width: parent.width
                        height: 28
                        radius: 7
                        property bool isCurrent: modelData.id === gcs.currentUser.id
                        color: isCurrent ? "#ECFDF5" : (uRowMouse.containsMouse ? "#F1F5F9" : "transparent")

                        MouseArea {
                            id: uRowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                rootWindow.userMenuOpen = false
                                gcs.switchUser(modelData.id)
                            }
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            Text {
                                text: modelData.name
                                color: isCurrent ? "#064E3B" : "#334155"
                                font.pixelSize: 11
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            Rectangle {
                                height: 18; width: roleLbl.width + 10; radius: 4
                                color: "#E2E8F0"
                                Text {
                                    id: roleLbl
                                    anchors.centerIn: parent
                                    text: rootWindow.tr(modelData.role)
                                    color: "#334155"
                                    font.pixelSize: 9
                                    font.bold: true
                                }
                            }
                            Rectangle {
                                visible: gcs.currentUser.role === "Administrador" && !isCurrent
                                width: 20
                                height: 20
                                radius: 5
                                color: delUserMouse.containsMouse ? "#FEE2E2" : "transparent"
                                z: 2 // <-- clave: lo pone por encima de uRowMouse

                                Text {
                                    anchors.centerIn: parent
                                    text: "✕"
                                    color: "#DC2626"
                                    font.pixelSize: 11
                                    font.bold: true
                                }

                                MouseArea {
                                    id: delUserMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: gcs.deleteUser(modelData.id)
                                }
                            }

                        }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: "#F1F5F9" }

                Rectangle {
                    visible: gcs.currentUser.role === "Administrador"
                    width: parent.width; height: 28; radius: 7
                    color: regMouse.containsMouse ? "#ECFDF5" : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left; anchors.leftMargin: 8
                        text: rootWindow.tr("registerNewUser")
                        color: "#047857"
                        font.pixelSize: 11
                        font.bold: true
                    }
                    MouseArea {
                        id: regMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            rootWindow.userMenuOpen = false
                            rootWindow.registerUserModalOpen = true
                        }
                    }
                }

                Rectangle {
                                    width: parent.width; height: 28; radius: 7
                                    color: logoutMouse.containsMouse ? "#F1F5F9" : "transparent"
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left; anchors.leftMargin: 8
                                        text: rootWindow.tr("logout")
                                        color: "#334155"
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: logoutMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            rootWindow.userMenuOpen = false
                                            rootWindow.logoutConfirmModalOpen = true
                                        }
                                    }
                                }

                                // <-- PEGA AQUÍ EL BOTÓN DE SALIR -->
                                Rectangle {
                                    visible: gcs.panelMode
                                    width: parent.width; height: 28; radius: 7
                                    color: exitMouse.containsMouse ? "#FEE2E2" : "transparent"
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left; anchors.leftMargin: 8
                                        text: gcs.lang === "en" ? "Exit application" : "Salir de la aplicación"
                                        color: "#B91C1C"
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: exitMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Qt.quit()
                                    }
                                }
                            } // <--- Esta llave cierra userDropCol
                        } // <--- Esta llave cierra el menú desplegable

                        // Notificaciones Toast inferiores derechas

        // Notificaciones Toast inferiores derechas
        Column {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 12
            spacing: 6
            z: 70

            Repeater {
                model: rootWindow.toastModel
                delegate: Rectangle {
                    width: Math.min(340, toastTxt.implicitWidth + 36)
                    height: toastTxt.implicitHeight + 14
                    radius: 10
                    color: {
                        if (model.kind === "success") return "#064E3B"
                        if (model.kind === "warning") return "#78350F"
                        if (model.kind === "error") return "#7F1D1D"
                        return "#0F172A"
                    }
                    border.width: 2
                    border.color: {
                        if (model.kind === "success") return "#10B981"
                        if (model.kind === "warning") return "#FBBF24"
                        if (model.kind === "error") return "#EF4444"
                        return "#475569"
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 8
                        Text {
                            id: toastTxt
                            text: model.msg
                            color: "#FFFFFF"
                            font.pixelSize: 11
                            font.bold: true
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "✕"
                            color: "#CBD5E1"
                            font.pixelSize: 11
                            font.bold: true
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: toastModel.remove(index)
                            }
                        }
                    }
                }
            }
        }

        // Superposición de Modales (Emergencia Bloqueante, Ajustes, Login, Perfiles, Cosechas)
        ModalsOverlay {
            anchors.fill: parent
            z: 100
            mainWindow: rootWindow
        }
    }
}