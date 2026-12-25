#include "greenhousecontroller.h"
#include <QDateTime>
#include <QtMath>
#include <QFile>
#include <QTextStream>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QStandardPaths>
#include <QDir>
#include <algorithm>

#ifdef Q_OS_WIN
#include <windows.h>
#endif

GreenhouseController::GreenhouseController(QObject *parent)
    : QObject(parent)
{
    initInitialData();
    onClockTick();

    connect(&m_clockTimer, &QTimer::timeout, this, &GreenhouseController::onClockTick);
    m_clockTimer.start(1000);

    connect(&m_simTimer, &QTimer::timeout, this, &GreenhouseController::onSimulationTick);
    m_simTimer.start(2000);

    m_alarmSound.setSource(QUrl(QStringLiteral("qrc:/alarma.wav")));
    m_alarmSound.setVolume(m_alarmVolume / 100.0);
}

void GreenhouseController::initInitialData()
{
    // Usuarios
    m_users = {
        QVariantMap{{"id", "u1"}, {"name", "Antonio"}, {"role", "Agricultor"}, {"avatar", "A"}},
        QVariantMap{{"id", "u2"}, {"name", "Lucía"}, {"role", "Técnica"}, {"avatar", "L"}},
        QVariantMap{{"id", "u3"}, {"name", "Carlos"}, {"role", "Administrador"}, {"avatar", "C"}}
    };
    m_currentUser = m_users.first().toMap();

    // Invernadero 1
    QVariantMap gh1{
        {"id", "gh1"},
        {"name", "Invernadero 1"},
        {"cropSummary", "Sec. A: Tomate Pera · Sec. B: Tomate Cherry"},
        {"tempIntC", 21.5},
        {"humIntPct", 72},
        {"radiationBaseWm2", 520},
        {"radiationWm2", 450},
        {"radiationCritWm2", 750},
        {"optTempMin", 18.0},
        {"optTempMax", 26.0},
        {"frostThresholdC", 2.0},
        {"pumpB1Status", "OK"},
        {"pumpB1On", true},
        {"pumpB2On", false},
        {"valveV1Open", true},
        {"valveV2Open", false},
        {"valvesStatus", "Abiertas"},
        {"windowsPct", 20},
        {"heatingOn", false},
        {"screensPct", 100},
        {"sectors", QVariantList{
            QVariantMap{{"id", "gh1-a"}, {"name", "Sector A"}, {"crop", "Tomate Pera"}, {"soilPct", 72.0}, {"irrigationOn", false}, {"valveOpen", true}},
            QVariantMap{{"id", "gh1-b"}, {"name", "Sector B"}, {"crop", "Tomate Cherry"}, {"soilPct", 68.0}, {"irrigationOn", false}, {"valveOpen", true}},
            QVariantMap{{"id", "gh1-c"}, {"name", "Sector C"}, {"crop", "Tomate Rama"}, {"soilPct", 70.0}, {"irrigationOn", false}, {"valveOpen", false}}
        }}
    };

    // Invernadero 2
    QVariantMap gh2{
        {"id", "gh2"},
        {"name", "Invernadero 2"},
        {"cropSummary", "Sec. A: Pimiento California · Sec. B: Pimiento Italiano"},
        {"tempIntC", 20.8},
        {"humIntPct", 65},
        {"radiationBaseWm2", 480},
        {"radiationWm2", 480},
        {"radiationCritWm2", 750},
        {"optTempMin", 20.0},
        {"optTempMax", 26.0},
        {"frostThresholdC", 4.0},
        {"pumpB1Status", "OK"},
        {"pumpB1On", false},
        {"pumpB2On", false},
        {"valveV1Open", true},
        {"valveV2Open", true},
        {"valvesStatus", "Abiertas"},
        {"windowsPct", 50},
        {"heatingOn", false},
        {"screensPct", 0},
        {"sectors", QVariantList{
            QVariantMap{{"id", "gh2-a"}, {"name", "Sector A"}, {"crop", "Pimiento California"}, {"soilPct", 65.0}, {"irrigationOn", true}, {"valveOpen", true}},
            QVariantMap{{"id", "gh2-b"}, {"name", "Sector B"}, {"crop", "Pimiento Italiano"}, {"soilPct", 62.0}, {"irrigationOn", false}, {"valveOpen", false}},
            QVariantMap{{"id", "gh2-c"}, {"name", "Sector C"}, {"crop", "Pimiento Lamuyo"}, {"soilPct", 68.0}, {"irrigationOn", false}, {"valveOpen", true}}
        }}
    };

    // Invernadero 3
    QVariantMap gh3{
        {"id", "gh3"},
        {"name", "Invernadero 3"},
        {"cropSummary", "Sec. A: Pepino Holandés · Sec. B: Berenjena"},
        {"tempIntC", 24.0},
        {"humIntPct", 65},
        {"radiationBaseWm2", 540},
        {"radiationWm2", 410},
        {"radiationCritWm2", 750},
        {"optTempMin", 19.0},
        {"optTempMax", 27.0},
        {"frostThresholdC", 3.0},
        {"pumpB1Status", "OK"},
        {"pumpB1On", true},
        {"pumpB2On", false},
        {"valveV1Open", false},
        {"valveV2Open", false},
        {"valvesStatus", "CERRADAS"},
        {"windowsPct", 75},
        {"heatingOn", false},
        {"screensPct", 50},
        {"sectors", QVariantList{
            QVariantMap{{"id", "gh3-a"}, {"name", "Sector A"}, {"crop", "Pepino Holandés"}, {"soilPct", 65.0}, {"irrigationOn", false}, {"valveOpen", false}},
            QVariantMap{{"id", "gh3-b"}, {"name", "Sector B"}, {"crop", "Berenjena"}, {"soilPct", 64.0}, {"irrigationOn", false}, {"valveOpen", false}},
            QVariantMap{{"id", "gh3-c"}, {"name", "Sector C"}, {"crop", "Calabacín"}, {"soilPct", 66.0}, {"irrigationOn", false}, {"valveOpen", false}}
        }}
    };

    m_greenhouses = {gh1, gh2, gh3};

    // Estadísticas acumuladas Top 5 errores
    m_errorHistoryStats = {
        QVariantMap{{"code", "ERR-SN03"}, {"label", "Error Sensor Humedad"}, {"count", 14}},
        QVariantMap{{"code", "ERR-TH01"}, {"label", "Alerta Helada / Frío"}, {"count", 9}},
        QVariantMap{{"code", "ERR-PM02"}, {"label", "Avería Bomba Riego"}, {"count", 7}},
        QVariantMap{{"code", "ERR-HY04"}, {"label", "Corte Suministro Agua"}, {"count", 5}},
        QVariantMap{{"code", "ERR-VN05"}, {"label", "Fallo Motor Ventanas"}, {"count", 3}}
    };

    // Registro histórico de incidencias
    m_incidents = {
        QVariantMap{
            {"id", "inc-101"}, {"code", "ERR-SN03"}, {"time", "10:15:20"}, {"date", "15/12/2026"},
            {"ghName", "Invernadero 2"}, {"sectorName", "Sector B"}, {"type", "Error Sensor"},
            {"reason", "Humedad de suelo en 62% con fluctuación de lectura"},
            {"rootCause", "Deriva capacitiva en sonda de sustrato o humedad en conector M12."},
            {"severity", "Media"}, {"status", "Resuelta"},
            {"recommendation", "Verificar ciclo de riego por goteo y limpiar bornes del nodo."}
        },
        QVariantMap{
            {"id", "inc-102"}, {"code", "ERR-VN05"}, {"time", "09:40:05"}, {"date", "15/12/2026"},
            {"ghName", "Invernadero 1"}, {"sectorName", "General"}, {"type", "Ventilación"},
            {"reason", "Retardo en recorrido de apertura cenital al 20%"},
            {"rootCause", "Fricción mecánica en cremallera de ventana norte por condensación."},
            {"severity", "Baja"}, {"status", "Resuelta"},
            {"recommendation", "Mantener control automático y lubricar guías en revisión semanal."}
        },
        QVariantMap{
            {"id", "inc-103"}, {"code", "ERR-TH01"}, {"time", "06:12:44"}, {"date", "14/12/2026"},
            {"ghName", "Invernadero 2"}, {"sectorName", "Sector A"}, {"type", "Helada"},
            {"reason", "Descenso térmico nocturno próximo al umbral de seguridad (4.2 °C)"},
            {"rootCause", "Inversión térmica exterior de madrugada con ventanas abiertas al 15%."},
            {"severity", "Alta"}, {"status", "Resuelta"},
            {"recommendation", "Cerrar ventanas al 0% y activar calefacción preventiva."}
        }
    };

    // Serie histórica inicial
    m_historySeries = {
        QVariantMap{{"label", "00:00"}, {"gh1", 18.2}, {"gh2", 17.8}, {"gh3", 18.9}, {"ext", 12.1}, {"soil", 67}},
        QVariantMap{{"label", "03:00"}, {"gh1", 17.4}, {"gh2", 16.9}, {"gh3", 18.0}, {"ext", 11.0}, {"soil", 66}},
        QVariantMap{{"label", "06:00"}, {"gh1", 18.0}, {"gh2", 17.5}, {"gh3", 18.6}, {"ext", 12.4}, {"soil", 65}},
        QVariantMap{{"label", "09:00"}, {"gh1", 20.6}, {"gh2", 19.9}, {"gh3", 22.1}, {"ext", 15.0}, {"soil", 68}},
        QVariantMap{{"label", "11:19"}, {"gh1", 21.5}, {"gh2", 20.8}, {"gh3", 24.0}, {"ext", 16.2}, {"soil", 68}}
    };

    // Perfiles de cultivo
    m_cropProfiles = {
        QVariantMap{
            {"id", "cp1"}, {"name", "Tomate Pera Mediterráneo"},
            {"frost", 2.0}, {"tmin", 12.0}, {"toptmin", 18.0}, {"toptmax", 26.0}, {"tmax", 35.0},
            {"smin", 55}, {"smax", 78}, {"rad", 750},
            {"agro", "Requiere ventilación diurna para evitar condensación y mildiu."}
        },
        QVariantMap{
            {"id", "cp2"}, {"name", "Pimiento California Rojo"},
            {"frost", 4.0}, {"tmin", 14.0}, {"toptmin", 20.0}, {"toptmax", 26.0}, {"tmax", 34.0},
            {"smin", 60}, {"smax", 80}, {"rad", 700},
            {"agro", "Sensible a descensos térmicos nocturnos por debajo de 12 °C."}
        },
        QVariantMap{
            {"id", "cp3"}, {"name", "Pepino Holandés"},
            {"frost", 3.0}, {"tmin", 15.0}, {"toptmin", 19.0}, {"toptmax", 27.0}, {"tmax", 36.0},
            {"smin", 62}, {"smax", 82}, {"rad", 720},
            {"agro", "Alta demanda hídrica y humedad ambiental estable."}
        }
    };

    // Cosechas registradas
    m_harvests = {
        QVariantMap{{"id", "hv1"}, {"gh", "Invernadero 1"}, {"sector", "Sector A"}, {"crop", "Tomate Pera"}, {"area", 600}, {"start", "2026-03-10"}, {"estKg", 5400}, {"state", "En Producción"}},
        QVariantMap{{"id", "hv2"}, {"gh", "Invernadero 2"}, {"sector", "Sector A"}, {"crop", "Pimiento California"}, {"area", 550}, {"start", "2026-04-01"}, {"estKg", 3900}, {"state", "En Producción"}},
        QVariantMap{{"id", "hv3"}, {"gh", "Invernadero 3"}, {"sector", "Sector A"}, {"crop", "Pepino Holandés"}, {"area", 500}, {"start", "2026-05-12"}, {"estKg", 4600}, {"state", "Floración / Cuajado"}}
    };
}

int GreenhouseController::unresolvedIncidentCount() const
{
    int count = 0;
    for (const QVariant &v : m_incidents) {
        if (v.toMap().value("status").toString() != QStringLiteral("Resuelta")) {
            ++count;
        }
    }
    return count;
}

QString GreenhouseController::trText(const QString &key) const
{
    static const QMap<QString, QMap<QString, QString>> dict = {
        {"es", {
                   // --- main.qml ---
                   {"subtitle", "Control de Invernaderos"},
                   {"statusRunning", "En Marcha"},
                   {"statusAlert", "Alerta Activa"},
                   {"statusEmergency", "Emergencia Crítica"},
                   {"navNexo", "Inicio"},
                   {"navSupervision", "Supervisión"},
                   {"navControl", "Control Manual"},
                   {"navIncidents", "Incidencias"},
                   {"navHistory", "Histórico"},
                   {"navCrops", "Cultivos"},
                   {"alertBtn", "Alerta"},
                   {"officeView", "Vista Oficina"},
                   {"panelView", "Panel 1024×600"},
                   {"switchProfile", "Cambiar perfil"},
                   {"registerNewUser", "+ Registrar Nuevo Usuario"},
                   {"logout", "Cerrar Sesión"},

                   // --- NexoView.qml ---
                   {"nexoTitle", "Inicio — Supervisión General"},
                   {"nexoSubtitle", "Los 3 invernaderos visibles en paralelo ajustados a la pantalla."},
                   {"openGh", "Abrir Invernadero"},
                   {"liveSim", "Simulación Viva"},
                   {"pausedSim", "Pausada"},
                   {"simFaults", "Simulador de Fallos"},
                   {"extFarm", "Exterior Finca"},
                   {"extHum", "Humedad Ext"},
                   {"statusFaultBadge", "FALLO"},
                   {"statusAlertBadge", "ALERTA"},
                   {"statusOk", "OK"},
                   {"tempInt", "Temperatura interior"},
                   {"optimal", "Óptimo"},
                   {"optimalBadge", "Óptima"},
                   {"frostFault", "Fallo helada"},
                   {"lowAlert", "Alerta baja"},
                   {"highAlert", "Alerta alta"},
                   {"humInt", "Humedad interior"},
                   {"soilHum", "Humedad suelo (Sectores A / B / C)"},
                   {"radiation", "Radiación"},
                   {"critShort", "Crit."},
                   {"actuatorsStatus", "Estado de actuadores"},
                   {"pumpB1", "Bomba B1"},
                   {"blockedShort", "Bloqueada"},
                   {"faultShort", "Avería"},
                   {"valves", "Válvulas"},
                   {"open", "Abiertas"},
                   {"closed", "Cerradas"},
                   {"heating", "Calefacción"},
                   {"windows", "Ventanas"},
                   {"openShort", "Abiertas"},
                   {"closedShort", "Cerradas."},
                   {"screens", "Mallas Sombreo"},
                   {"deployedShort", "Desplegada"},
                   {"retractedShort", "Recogidas"},
                   {"simAlertTitle", "Simular alerta"},
                   {"simFrost", "❄ Fallo Helada (Inv. 2 - Sector A)"},
                   {"simPump", "⚙ Avería Bomba B1 (Inv. 1)"},
                   {"simSensor", "📡 Alerta Sensor Suelo (Inv. 3 - Sec. B)"},
                   {"simWater", "💧 Corte General de Agua"},
                   {"simReset", "✅ Restablecer Todo Normal"},
                   {"Invernadero 1", "Invernadero 1"},
                   {"Invernadero 2", "Invernadero 2"},
                   {"Invernadero 3", "Invernadero 3"},

                   // --- Comunes ---
                   {"backHome", "← Inicio"},
                   {"cancel", "Cancelar"},
                   {"done", "Listo"},

                   // --- ControlView.qml ---
                   {"controlTitle", "Control Manual de Actuadores"},
                   {"conflictTitleHeating", "Ventanas cenitales abiertas"},
                   {"conflictTitleWindows", "Calefacción encendida"},
                   {"conflictMsgHeating", "Las ventanas cenitales están abiertas (%1%), por lo que encender la calefacción provocará pérdida de temperatura.\n\nAntes de continuar con la acción, ¿desea encender la calefacción?"},
                   {"conflictMsgWindows", "La calefacción está encendida, por lo que abrir las ventanas cenitales (del %1% al %2%) provocará pérdida de temperatura.\n\nAntes de continuar con la acción, ¿desea abrir las ventanas?"},
                   {"turnOn", "Encender"},
                   {"openAction", "Abrir"},
                   {"blockedRF69", "Bloqueada RF-69"},
                   {"stateOn", "Encendida"},
                   {"stateOff", "Apagada"},
                   {"pumpB2", "Bomba B2"},
                   {"valveV1", "Válvula V1"},
                   {"valveV2", "Válvula V2"},
                   {"openSingle", "Abierta"},
                   {"closedSingle", "Cerrada"},
                   {"roofWindows", "Ventanas cenitales"},
                   {"close0", "0% Cerrar"},
                   {"open100", "Abrir 100%"},
                   {"shadeScreens", "Mallas de sombreo"},
                   {"deployed", "Desplegadas"},
                   {"retracted", "Recogidas"},
                   {"retract0", "0% Recoger"},
                   {"deploy100", "Desplegar 100%"},

                   // --- HistoryView.qml ---
                   {"historyTitle", "Histórico Climático y Análisis de Errores"},
                   {"exportCsv", "↓ Exportar Errores (CSV)"},
                   {"exportJson", "Exportar JSON"},
                   {"thermalEvolution", "Evolución Térmica de Invernaderos"},
                   {"last24h", "Últimas 24h"},
                   {"ghShort1", "Inv. 1"},
                   {"ghShort2", "Inv. 2"},
                   {"ghShort3", "Inv. 3"},
                   {"top5ErrorsTitle", "Top 5 Errores Más Frecuentes"},
                   {"top5ErrorsSub", "Ocurrencias acumuladas por código de fallo"},
                   {"totalFaults", "Total: %1 fallos"},

                   // --- CropsView.qml ---
                   {"cropsTitle", "Perfiles de Cultivo y Cosechas"},
                   {"newProfile", "+ Nuevo Perfil"},
                   {"newHarvest", "+ Nueva Cosecha"},
                   {"edit", "Editar"},
                   {"frostMin", "Helada / Mín:"},
                   {"optimalColon", "Óptima:"},
                   {"maxRad", "Máxima / Rad.:"},
                   {"soilColon", "Suelo:"},
                   {"registeredHarvests", "Cosechas Registradas"},
                   {"colGhSector", "Invernadero / Sector"},
                   {"colCrop", "Cultivo"},
                   {"colArea", "Superficie"},
                   {"colEstimate", "Estimación"},
                   {"colState", "Estado"},{"nameLabel", "Nombre"},
                 {"namePlaceholder", "Ej. Marta"},
                 {"roleLabel", "Rol"},
                 {"registerBtn", "Registrar"},
                 {"saveBtn", "Guardar"},
                 {"newProfileTitle", "Nuevo Perfil de Cultivo"},
                 {"editProfileTitle", "Editar Perfil de Cultivo"},
                 {"profileNamePh", "Nombre (ej. Tomate Pera)"},
                 {"frostLabel", "Helada (°C)"},
                 {"tMinLabel", "Tª Mín (°C)"},
                 {"tOptMinLabel", "Ópt. Mín (°C)"},
                 {"tOptMaxLabel", "Ópt. Máx (°C)"},
                 {"tMaxLabel", "Tª Máx (°C)"},
                 {"radLabel", "Rad. (W/m²)"},
                 {"soilMinLabel", "Suelo Mín (%)"},
                 {"soilMaxLabel", "Suelo Máx (%)"},
                 {"agroNotePh", "Nota agronómica"},
                 {"newHarvestTitle", "Registrar Nueva Cosecha"},
                 {"cropPh", "Cultivo (ej. Tomate Cherry)"},
                 {"areaLabel", "Superficie (m²)"},
                 {"estKgLabel", "Estimación (kg)"},
                 {"logoutConfirmTitle", "Cerrar Sesión"},
                 {"logoutConfirmMsg", "¿Seguro que deseas cerrar la sesión actual?"},
                 {"confirmLogoutBtn", "Sí, cerrar sesión"},

                   // --- IncidentsView.qml ---
                   {"incidentsTitle", "Registro de Incidencias"},
                   {"diagnostics", "Diagnóstico"},
                   {"exportCsvShort", "Exportar CSV"},
                   {"colTime", "HORA"},
                   {"colCode", "CÓDIGO"},
                   {"colReasonCause", "MOTIVO Y CAUSA PRINCIPAL"},
                   {"colSeverity", "GRAVEDAD"},
                   {"colRecommendations", "RECOMENDACIONES"},
                   {"causePrefix", "Causa:"},
                   {"defaultCause", "Desviación en parámetro controlado."},

                   // --- ModalsOverlay.qml ---
                   {"criticalFault", "Fallo crítico"},
                   {"preventiveAlert", "Alerta preventiva"},
                   {"attendedStatus", "En atención"},
                   {"activeStatus", "Activa"},
                   {"lockedNotice", "Interfaz bloqueada hasta confirmar lectura o cerrar este aviso"},
                   {"errorReason", "Motivo del error"},
                   {"rootCauseDetected", "Causa principal detectada"},
                   {"systemRecommendation", "! Recomendación del sistema"},
                   {"markAttended", "Marcar En Atención"},
                   {"understoodClose", "Entendido / Cerrar Aviso"},
                   {"globalSettings", "Configuración global"},
                   {"globalSettingsSub", "Preferencias de visualización, unidades y alertas"},
                   {"tempUnits", "Unidades de temperatura"},
                   {"alarmVolume", "Volumen de alarmas acústicas"},
                   {"testSound", "Probar sonido"},
                   {"highContrastMode", "Modo alto contraste"},
                   {"highContrastSub", "Refuerza bordes y contraste bajo luz solar directa"},
                   {"popupNotifications", "Notificaciones emergentes"},
                   {"popupNotificationsSub", "Muestra avisos en pantalla ante acciones o cambios"},

                 // --- Roles ---
                 {"Agricultor", "Agricultor"},
                 {"Técnica", "Técnica"},
                 {"Administrador", "Administrador"},

                 // --- Estados de cosechas ---
                 {"En Producción", "En Producción"},
                 {"Floración / Cuajado", "Floración / Cuajado"},
                 {"Registrada", "Registrada"},

                 // --- Gravedad de incidencias ---
                 {"Crítica", "Crítica"},
                 {"Alta", "Alta"},
                 {"Media", "Media"},
                 {"Baja", "Baja"},
                 {"Alerta", "Alerta"},

                 // --- Estados de incidencias ---
                 {"Activa", "Activa"},
                 {"En Atención", "En Atención"},
                 {"Resuelta", "Resuelta"},

                 // --- Sectores y General ---
                 {"General Finca", "General Finca"},
                 {"General", "General"},
                 {"Sector A", "Sector A"},
                 {"Sector B", "Sector B"},
                 {"Sector C", "Sector C"},
                 {"Riego Principal", "Riego Principal"},
                 {"Acometida Principal", "Acometida Principal"},

                   // --- SupervisionView.qml ---
                   {"openV1V2", "Abiertas (V1 y V2)"},
                   {"openV1", "Abiertas (V1)"},
                   {"openV2", "Abiertas (V2)"},
                   {"exteriorShort", "Exterior"},
                   {"manualControlArrow", "Control Manual →"},
                   {"optimalRange", "Rango óptimo"},
                   {"blockedLabel", "Bloqueada"},
                   {"faultLabel", "Avería"},
                   {"noWater", "Sin agua"},
                   {"frostOff", "Helada · Off"},
                   {"criticalWord", "Crítico"},
                   {"criticalRetracted", "Crítico · Recogidas"},
                   {"pumpsValvesDetail", "Detalle de bombas y válvulas"},
                   {"mainPumpB1", "Bomba principal B1:"},
                   {"operational", "Operativa"},
                   {"backupPumpB2", "Bomba respaldo B2:"},
                   {"onActive", "ON (activa)"},
                   {"offStandby", "Off (en espera)"},
                   {"valvesV1V2Label", "Válvula V1 / Válvula V2:"}
               }},
        {"en", {
                   // --- main.qml ---
                   {"subtitle", "Greenhouse Control"},
                   {"statusRunning", "Running"},
                   {"statusAlert", "Active Alert"},
                   {"statusEmergency", "Critical Emergency"},
                   {"navNexo", "Home"},
                   {"navSupervision", "Supervision"},
                   {"navControl", "Manual Control"},
                   {"navIncidents", "Incidents"},
                   {"navHistory", "History"},
                   {"navCrops", "Crops"},
                   {"alertBtn", "Alert"},
                   {"officeView", "Office View"},
                   {"panelView", "Panel 1024×600"},
                   {"switchProfile", "Switch profile"},
                   {"registerNewUser", "+ Register New User"},
                   {"logout", "Log Out"},
                   {"Invernadero 1", "Greenhouse 1"},
                   {"Invernadero 2", "Greenhouse 2"},
                   {"Invernadero 3", "Greenhouse 3"},

                   // --- NexoView.qml ---
                   {"nexoTitle", "Home - General Supervision"},
                   {"nexoSubtitle", "All 3 greenhouses side by side fitted to the screen."},
                   {"openGh", "Open Greenhouse"},
                   {"liveSim", "Live Simulation"},
                   {"pausedSim", "Paused"},
                   {"simFaults", "Fault Simulator"},
                   {"extFarm", "Outdoor Farm"},
                   {"extHum", "Outdoor Hum"},
                   {"statusFaultBadge", "FAULT"},
                   {"statusAlertBadge", "ALERT"},
                   {"statusOk", "OK"},
                   {"tempInt", "Indoor temperature"},
                   {"optimal", "Optimal"},
                   {"optimalBadge", "Optimal"},
                   {"frostFault", "Frost fault"},
                   {"lowAlert", "Low alert"},
                   {"highAlert", "High alert"},
                   {"humInt", "Indoor humidity"},
                   {"soilHum", "Soil moisture (Sectors A / B / C)"},
                   {"radiation", "Radiation"},
                   {"critShort", "Crit."},
                   {"actuatorsStatus", "Actuators status"},
                   {"pumpB1", "Pump B1"},
                   {"blockedShort", "Locked"},
                   {"faultShort", "Fault"},
                   {"valves", "Valves"},
                   {"open", "Open"},
                   {"closed", "Closed"},
                   {"heating", "Heating"},
                   {"windows", "Windows"},
                   {"openShort", "Open"},
                   {"closedShort", "Closed"},
                   {"screens", "Shade Screens"},
                   {"deployedShort", "Deployed"},
                   {"retractedShort", "Retracted"},
                   {"simAlertTitle", "Simulate alert"},
                   {"simFrost", "❄ Frost Fault (GH 2 - Sector A)"},
                   {"simPump", "⚙ Pump B1 Fault (GH 1)"},
                   {"simSensor", "📡 Soil Sensor Alert (GH 3 - Sec. B)"},
                   {"simWater", "💧 Main Water Cut"},
                   {"simReset", "✅ Reset All to Normal"},

                   // --- Common ---
                   {"backHome", "← Home"},
                   {"cancel", "Cancel"},
                   {"done", "Done"},

                   // --- ControlView.qml ---
                   {"controlTitle", "Manual Actuator Control"},
                   {"conflictTitleHeating", "Roof windows are open"},
                   {"conflictTitleWindows", "Heating is on"},
                   {"conflictMsgHeating", "The roof windows are open (%1%), so turning on the heating will cause heat loss.\n\nBefore continuing, do you want to turn on the heating?"},
                   {"conflictMsgWindows", "The heating is on, so opening the roof windows (from %1% to %2%) will cause heat loss.\n\nBefore continuing, do you want to open the windows?"},
                   {"turnOn", "Turn on"},
                   {"openAction", "Open"},
                   {"blockedRF69", "Locked RF-69"},
                   {"stateOn", "On"},
                   {"stateOff", "Off"},
                   {"pumpB2", "Pump B2"},
                   {"valveV1", "Valve V1"},
                   {"valveV2", "Valve V2"},
                   {"openSingle", "Open"},
                   {"closedSingle", "Closed"},
                   {"roofWindows", "Roof windows"},
                   {"close0", "0% Close"},
                   {"open100", "Open 100%"},
                   {"shadeScreens", "Shade screens"},
                   {"deployed", "Deployed"},
                   {"retracted", "Retracted"},
                   {"retract0", "0% Retract"},
                   {"deploy100", "Deploy 100%"},

                   // --- HistoryView.qml ---
                   {"historyTitle", "Climate History & Error Analysis"},
                   {"exportCsv", "↓ Export Errors (CSV)"},
                   {"exportJson", "Export JSON"},
                   {"thermalEvolution", "Greenhouse Thermal Evolution"},
                   {"last24h", "Last 24h"},
                   {"ghShort1", "GH 1"},
                   {"ghShort2", "GH 2"},
                   {"ghShort3", "GH 3"},
                   {"top5ErrorsTitle", "Top 5 Most Frequent Errors"},
                   {"top5ErrorsSub", "Accumulated occurrences by fault code"},
                   {"totalFaults", "Total: %1 faults"},

                   // --- CropsView.qml ---
                   {"cropsTitle", "Crop Profiles & Harvests"},
                   {"newProfile", "+ New Profile"},
                   {"newHarvest", "+ New Harvest"},
                   {"edit", "Edit"},
                   {"frostMin", "Frost / Min:"},
                   {"optimalColon", "Optimal:"},
                   {"maxRad", "Max / Rad.:"},
                   {"soilColon", "Soil:"},
                   {"registeredHarvests", "Registered Harvests"},
                   {"colGhSector", "Greenhouse / Sector"},
                   {"colCrop", "Crop"},
                   {"colArea", "Area"},
                   {"colEstimate", "Estimate"},
                   {"colState", "Status"},
                 {"nameLabel", "Name"},
                 {"namePlaceholder", "e.g. Marta"},
                 {"roleLabel", "Role"},
                 {"registerBtn", "Register"},
                 {"saveBtn", "Save"},
                 {"newProfileTitle", "New Crop Profile"},
                 {"editProfileTitle", "Edit Crop Profile"},
                 {"profileNamePh", "Name (e.g. Pear Tomato)"},
                 {"frostLabel", "Frost (°C)"},
                 {"tMinLabel", "Min Temp (°C)"},
                 {"tOptMinLabel", "Opt. Min (°C)"},
                 {"tOptMaxLabel", "Opt. Max (°C)"},
                 {"tMaxLabel", "Max Temp (°C)"},
                 {"radLabel", "Rad. (W/m²)"},
                 {"soilMinLabel", "Min Soil (%)"},
                 {"soilMaxLabel", "Max Soil (%)"},
                 {"agroNotePh", "Agronomic note"},
                 {"newHarvestTitle", "Register New Harvest"},
                 {"cropPh", "Crop (e.g. Cherry Tomato)"},
                 {"areaLabel", "Area (m²)"},
                 {"estKgLabel", "Estimate (kg)"},
                 {"logoutConfirmTitle", "Log Out"},
                 {"logoutConfirmMsg", "Are you sure you want to log out of the current session?"},
                 {"confirmLogoutBtn", "Yes, log out"},

                   // --- IncidentsView.qml ---
                   {"incidentsTitle", "Incident Log"},
                   {"diagnostics", "Diagnostics"},
                   {"exportCsvShort", "Export CSV"},
                   {"colTime", "TIME"},
                   {"colCode", "CODE"},
                   {"colReasonCause", "REASON AND ROOT CAUSE"},
                   {"colSeverity", "SEVERITY"},
                   {"colRecommendations", "RECOMMENDATIONS"},
                   {"causePrefix", "Cause:"},
                   {"defaultCause", "Deviation in controlled parameter."},

                   // --- ModalsOverlay.qml ---
                   {"criticalFault", "Critical fault"},
                   {"preventiveAlert", "Preventive alert"},
                   {"attendedStatus", "Attended"},
                   {"activeStatus", "Active"},
                   {"lockedNotice", "Interface locked until this alert is acknowledged or closed"},
                   {"errorReason", "Error reason"},
                   {"rootCauseDetected", "Main root cause detected"},
                   {"systemRecommendation", "! System recommendation"},
                   {"markAttended", "Mark as Attended"},
                   {"understoodClose", "Got it / Close Alert"},
                   {"globalSettings", "Global settings"},
                   {"globalSettingsSub", "Display preferences, units and alerts"},
                   {"tempUnits", "Temperature units"},
                   {"alarmVolume", "Acoustic alarm volume"},
                   {"testSound", "Test sound"},
                   {"highContrastMode", "High contrast mode"},
                   {"highContrastSub", "Enhances borders and contrast under direct sunlight"},
                   {"popupNotifications", "Pop-up notifications"},
                   {"popupNotificationsSub", "Shows on-screen notices for actions or changes"},

                 // --- Roles ---
                 {"Agricultor", "Farmer"},
                 {"Técnica", "Technician"},
                 {"Administrador", "Administrator"},

                 // --- Harvest states ---
                 {"En Producción", "In Production"},
                 {"Floración / Cuajado", "Flowering / Fruit Set"},
                 {"Registrada", "Registered"},

                 // --- Incident severity ---
                 {"Crítica", "Critical"},
                 {"Alta", "High"},
                 {"Media", "Medium"},
                 {"Baja", "Low"},
                 {"Alerta", "Alert"},

                 // --- Incident status ---
                 {"Activa", "Active"},
                 {"En Atención", "Attended"},
                 {"Resuelta", "Resolved"},

                 // --- Sectors & General ---
                 {"General Finca", "Whole Farm"},
                 {"General", "General"},
                 {"Sector A", "Sector A"},
                 {"Sector B", "Sector B"},
                 {"Sector C", "Sector C"},
                 {"Riego Principal", "Main Irrigation"},
                 {"Acometida Principal", "Main Water Supply"},

                   // --- SupervisionView.qml ---
                   {"openV1V2", "Open (V1 & V2)"},
                   {"openV1", "Open (V1)"},
                   {"openV2", "Open (V2)"},
                   {"exteriorShort", "Outdoor"},
                   {"manualControlArrow", "Manual Control →"},
                   {"optimalRange", "Optimal range"},
                   {"blockedLabel", "Locked"},
                   {"faultLabel", "Fault"},
                   {"noWater", "No water"},
                   {"frostOff", "Frost · Off"},
                   {"criticalWord", "Critical"},
                   {"criticalRetracted", "Critical · Retracted"},
                   {"pumpsValvesDetail", "Pumps & valves detail"},
                   {"mainPumpB1", "Main pump B1:"},
                   {"operational", "Operational"},
                   {"backupPumpB2", "Backup pump B2:"},
                   {"onActive", "On (active)"},
                   {"offStandby", "Off (standby)"},
                   {"valvesV1V2Label", "Valve V1 / Valve V2:"}
               }}
    };

    const auto langPack = dict.value(m_lang, dict.value("es"));
    return langPack.value(key, dict.value("es").value(key, key));
}

QString GreenhouseController::fmtTemp(double tempC) const
{
    if (m_tempUnit == QStringLiteral("F")) {
        const double f = (tempC * 9.0) / 5.0 + 32.0;
        return QString::number(f, 'f', 1) + QStringLiteral(" °F");
    }
    return QString::number(tempC, 'f', 1) + QStringLiteral(" °C");
}

double GreenhouseController::convertTempValue(double tempC) const
{
    if (m_tempUnit == QStringLiteral("F")) {
        return std::round(((tempC * 9.0) / 5.0 + 32.0) * 10.0) / 10.0;
    }
    return tempC;
}

void GreenhouseController::onClockTick()
{
    const QDateTime now = QDateTime::currentDateTime();
    m_clockTime = now.toString(QStringLiteral("HH:mm:ss"));
    m_clockDate = now.toString(QStringLiteral("dd/MM/yyyy"));
    emit clockChanged();
}

void GreenhouseController::onSimulationTick()
{
    if (!m_liveSimRunning || m_emergencyPopupOpen)
        return;

    ++m_simTickCount;

    for (int idx = 0; idx < m_greenhouses.size(); ++idx) {
        QVariantMap gh = m_greenhouses[idx].toMap();

        // 1. Radiación solar efectiva atenuada por mallas de sombreo
        const double solarWave = qSin((m_simTickCount + idx * 2) * 0.35) * 14.0;
        const double rawSolar = qMax(120.0, gh.value("radiationBaseWm2").toDouble() + solarWave);
        const int screensPct = gh.value("screensPct").toInt();
        const double shadeFactor = 1.0 - (screensPct / 100.0) * 0.55;
        const int radWm2 = qRound(rawSolar * shadeFactor);
        gh["radiationWm2"] = radWm2;

        // 2. Evolución térmica interior
        double tempIntC = gh.value("tempIntC").toDouble();
        const bool heatingOn = gh.value("heatingOn").toBool();
        const int windowsPct = gh.value("windowsPct").toInt();

        const double passiveEq = m_exteriorTempC + (radWm2 / 145.0);
        const double passiveDrift = (passiveEq - tempIntC) * 0.03;
        const double heatGain = heatingOn ? 0.32 : 0.0;
        const double ventCooling = (windowsPct / 100.0) * ((m_exteriorTempC - tempIntC) * 0.09);

        double nextTemp = qBound(-2.0, tempIntC + passiveDrift + heatGain + ventCooling, 42.0);
        nextTemp = std::round(nextTemp * 10.0) / 10.0;
        gh["tempIntC"] = nextTemp;

        // 3. Humedad de suelo por sectores según bombas y válvulas
        const bool pumpB1On = gh.value("pumpB1On").toBool();
        const QString pumpB1Status = gh.value("pumpB1Status").toString();
        const bool pumpB2On = gh.value("pumpB2On").toBool();
        const bool valveV1Open = gh.value("valveV1Open").toBool();
        const bool valveV2Open = gh.value("valveV2Open").toBool();

        const bool hasWaterSupply = !m_waterCutActive && ((pumpB1On && pumpB1Status == QStringLiteral("OK")) || pumpB2On);
        const int activeValvesCount = (valveV1Open ? 1 : 0) + (valveV2Open ? 1 : 0);
        const bool isIrrigating = hasWaterSupply && activeValvesCount > 0;

        const double evapLoss = 0.14 + qMax(0.0, (nextTemp - 20.0) * 0.015);
        const double irrigationGain = isIrrigating ? (0.45 + activeValvesCount * 0.25) : 0.0;

        QVariantList sectors = gh.value("sectors").toList();
        for (int s = 0; s < sectors.size(); ++s) {
            QVariantMap sec = sectors[s].toMap();
            double soil = sec.value("soilPct").toDouble();
            double nextSoil = qBound(18.0, soil + (irrigationGain - evapLoss), 90.0);
            nextSoil = std::round(nextSoil * 10.0) / 10.0;
            sec["soilPct"] = nextSoil;
            sec["irrigationOn"] = isIrrigating;
            sectors[s] = sec;
        }
        gh["sectors"] = sectors;

        // 4. Humedad relativa interior
        int humIntPct = gh.value("humIntPct").toInt();
        const double ventHumExchange = (windowsPct / 100.0) * ((m_exteriorHumidity - humIntPct) * 0.07);
        const double mistGain = isIrrigating ? 0.25 : 0.0;
        const double heatDry = heatingOn ? -0.22 : 0.05;
        const int nextHum = qBound(30, qRound(humIntPct + ventHumExchange + mistGain + heatDry), 96);
        gh["humIntPct"] = nextHum;

        m_greenhouses[idx] = gh;
    }

    // Actualizar serie histórica cada 5 ciclos (~10s)
    if (m_simTickCount % 5 == 0) {
        const QString nowStr = QDateTime::currentDateTime().toString(QStringLiteral("HH:mm:ss"));
        double soilSum = 0.0;
        for (const QVariant &v : m_greenhouses) {
            const QVariantList secs = v.toMap().value("sectors").toList();
            if (!secs.isEmpty())
                soilSum += secs.first().toMap().value("soilPct").toDouble();
        }
        const int avgSoil = qRound(soilSum / qMax(1, m_greenhouses.size()));

        m_historySeries.append(QVariantMap{
            {"label", nowStr},
            {"gh1", m_greenhouses[0].toMap().value("tempIntC").toDouble()},
            {"gh2", m_greenhouses[1].toMap().value("tempIntC").toDouble()},
            {"gh3", m_greenhouses[2].toMap().value("tempIntC").toDouble()},
            {"ext", m_exteriorTempC},
            {"soil", avgSoil}
        });
        if (m_historySeries.size() > 12) {
            m_historySeries.removeFirst();
        }
        emit historyDataUpdated();
    }

    emit stateChanged();
}

void GreenhouseController::navigateTo(const QString &viewName)
{
    if (m_emergencyPopupOpen)
        return;
    m_currentView = viewName;
    emit stateChanged();
    if (viewName == QStringLiteral("historico")) {
        emit historyDataUpdated();
    }
}

void GreenhouseController::openGreenhouseDetail(const QString &ghId)
{
    if (m_emergencyPopupOpen)
        return;
    m_selectedGhId = ghId;
    m_currentView = QStringLiteral("supervision");
    emit stateChanged();
}

void GreenhouseController::selectGreenhouse(const QString &ghId)
{
    m_selectedGhId = ghId;
    emit stateChanged();
}

void GreenhouseController::togglePanelMode()
{
    if (m_emergencyPopupOpen)
        return;
    m_panelMode = !m_panelMode;
    emit stateChanged();
}

void GreenhouseController::setLang(const QString &newLang)
{
    m_lang = newLang;
    emit stateChanged();
}

void GreenhouseController::setTempUnit(const QString &unit)
{
    m_tempUnit = unit;
    emit stateChanged();
    emit historyDataUpdated();
}

void GreenhouseController::setAlarmVolume(int vol)
{
    m_alarmVolume = qBound(15, vol, 100);
    m_alarmSound.setVolume(m_alarmVolume / 100.0);
    emit stateChanged();
}

void GreenhouseController::setHighContrast(bool enabled)
{
    m_highContrast = enabled;
    emit stateChanged();
}

void GreenhouseController::setNotificationsEnabled(bool enabled)
{
    m_notificationsEnabled = enabled;
    emit stateChanged();
}

void GreenhouseController::playAlarmSound(const QString &kind)
{
    Q_UNUSED(kind)
    m_alarmSound.setVolume(m_alarmVolume / 100.0);
    m_alarmSound.stop();
    m_alarmSound.play();
}

void GreenhouseController::switchUser(const QString &userId)
{
    for (const QVariant &v : m_users) {
        const QVariantMap u = v.toMap();
        if (u.value("id").toString() == userId) {
            m_currentUser = u;
            emit stateChanged();
            notifyToast(QStringLiteral("Sesión iniciada como %1 (%2)")
                            .arg(u.value("name").toString(), u.value("role").toString()),
                        QStringLiteral("success"));
            return;
        }
    }
}

void GreenhouseController::registerUser(const QString &name, const QString &role)
{
    const QString trimmed = name.trimmed();
    if (trimmed.isEmpty())
        return;

    const QVariantMap newUser{
        {"id", QStringLiteral("u-%1").arg(QDateTime::currentMSecsSinceEpoch())},
        {"name", trimmed},
        {"role", role},
        {"avatar", trimmed.left(1).toUpper()}
    };
    m_users.append(newUser);
    emit stateChanged();
    notifyToast(QStringLiteral("Usuario %1 (%2) registrado.").arg(trimmed, role), QStringLiteral("success"));
}

void GreenhouseController::toggleLiveSimulation()
{
    m_liveSimRunning = !m_liveSimRunning;
    emit stateChanged();
    notifyToast(m_liveSimRunning
                    ? QStringLiteral("Simulación dinámica en tiempo real ACTIVADA.")
                    : QStringLiteral("Simulación dinámica PAUSADA."),
                QStringLiteral("info"));
}

void GreenhouseController::incrementErrorStat(const QString &code, const QString &label)
{
    for (int i = 0; i < m_errorHistoryStats.size(); ++i) {
        QVariantMap item = m_errorHistoryStats[i].toMap();
        if (item.value("code").toString() == code) {
            item["count"] = item.value("count").toInt() + 1;
            m_errorHistoryStats[i] = item;
            return;
        }
    }
    m_errorHistoryStats.append(QVariantMap{{"code", code}, {"label", label}, {"count", 1}});
}

void GreenhouseController::simulateFault(const QString &type)
{
    const QDateTime now = QDateTime::currentDateTime();
    const QString nowTime = now.toString(QStringLiteral("HH:mm:ss"));
    const QString nowDate = now.toString(QStringLiteral("dd/MM/yyyy"));

    if (type == QStringLiteral("reset")) {
        m_waterCutActive = false;

        QVariantMap gh1 = m_greenhouses[0].toMap();
        gh1["tempIntC"] = 21.5;
        gh1["pumpB1Status"] = "OK";
        gh1["pumpB1On"] = true;
        gh1["heatingOn"] = false;
        QVariantList s1 = gh1["sectors"].toList();
        QVariantMap s1a = s1[0].toMap();
        s1a["soilPct"] = 72.0;
        s1[0] = s1a;
        gh1["sectors"] = s1;
        m_greenhouses[0] = gh1;

        QVariantMap gh2 = m_greenhouses[1].toMap();
        gh2["tempIntC"] = 20.8;
        gh2["pumpB1Status"] = "OK";
        gh2["heatingOn"] = false;
        gh2["windowsPct"] = 50;
        QVariantList s2 = gh2["sectors"].toList();
        QVariantMap s2a = s2[0].toMap();
        s2a["soilPct"] = 65.0;
        s2[0] = s2a;
        gh2["sectors"] = s2;
        m_greenhouses[1] = gh2;

        QVariantMap gh3 = m_greenhouses[2].toMap();
        gh3["tempIntC"] = 24.0;
        gh3["pumpB1Status"] = "OK";
        gh3["heatingOn"] = false;
        QVariantList s3 = gh3["sectors"].toList();
        QVariantMap s3b = s3[1].toMap();
        s3b["soilPct"] = 64.0;
        s3[1] = s3b;
        gh3["sectors"] = s3;
        m_greenhouses[2] = gh3;

        m_activeEmergency.clear();
        m_emergencyPopupOpen = false;
        emit stateChanged();
        notifyToast(QStringLiteral("Todos los invernaderos restablecidos en estado normal."), QStringLiteral("success"));
        return;
    }

    QVariantMap incident;
    if (type == QStringLiteral("helada")) {
        QVariantMap gh2 = m_greenhouses[1].toMap();
        gh2["tempIntC"] = 1.2;
        m_greenhouses[1] = gh2;

        incident = QVariantMap{
            {"id", QStringLiteral("inc-%1").arg(now.toMSecsSinceEpoch())},
            {"code", "ERR-TH01"},
            {"time", nowTime},
            {"date", nowDate},
            {"ghId", "gh2"},
            {"ghName", "Invernadero 2"},
            {"sectorName", "Sector A"},
            {"type", "Fallo Crítico · Riesgo de Helada"},
            {"reason", QStringLiteral("Temperatura interior crítica en %1 por debajo del umbral de seguridad (%2).")
                           .arg(fmtTemp(1.2), fmtTemp(4.0))},
            {"rootCause", "Descenso brusco de temperatura nocturna con ventanas cenitales abiertas (50%) y calefacción apagada."},
            {"severity", "Crítica"},
            {"status", "Activa"},
            {"recommendation", "Activar calefacción de emergencia inmediatamente y cerrar ventanas cenitales al 0%."},
            {"quickActionType", "heat_gh2"},
            {"quickActionLabel", "Activar Calefacción y Cerrar Ventanas"}
        };
        incrementErrorStat(QStringLiteral("ERR-TH01"), QStringLiteral("Fallo Helada / Frío"));
    } else if (type == QStringLiteral("bomba")) {
        QVariantMap gh1 = m_greenhouses[0].toMap();
        gh1["pumpB1Status"] = "AVERÍA";
        gh1["pumpB1On"] = false;
        m_greenhouses[0] = gh1;

        incident = QVariantMap{
            {"id", QStringLiteral("inc-%1").arg(now.toMSecsSinceEpoch())},
            {"code", "ERR-PM02"},
            {"time", nowTime},
            {"date", nowDate},
            {"ghId", "gh1"},
            {"ghName", "Invernadero 1"},
            {"sectorName", "Riego Principal"},
            {"type", "Fallo Crítico · Avería Bomba B1"},
            {"reason", "Bomba principal B1 sin retorno de presión tras orden de arranque en Invernadero 1."},
            {"rootCause", "Disparo del relé magnetotérmico por sobrecorriente o cavitación en impulsión de Bomba B1."},
            {"severity", "Crítica"},
            {"status", "Activa"},
            {"recommendation", "Conmutar a línea de respaldo (Bomba B2) y avisar al técnico electromecánico."},
            {"quickActionType", "pump_b2_gh1"},
            {"quickActionLabel", "Conmutar a Bomba B2 (Respaldo)"}
        };
        incrementErrorStat(QStringLiteral("ERR-PM02"), QStringLiteral("Avería Bomba Riego"));
    } else if (type == QStringLiteral("sensor")) {
        QVariantMap gh3 = m_greenhouses[2].toMap();
        QVariantList s3 = gh3["sectors"].toList();
        QVariantMap s3b = s3[1].toMap();
        s3b["soilPct"] = 24.0;
        s3[1] = s3b;
        gh3["sectors"] = s3;
        m_greenhouses[2] = gh3;

        incident = QVariantMap{
            {"id", QStringLiteral("inc-%1").arg(now.toMSecsSinceEpoch())},
            {"code", "ERR-SN03"},
            {"time", nowTime},
            {"date", nowDate},
            {"ghId", "gh3"},
            {"ghName", "Invernadero 3"},
            {"sectorName", "Sector B"},
            {"type", "Alerta · Desviación Sensor Suelo"},
            {"reason", "Lectura anómala de humedad de sustrato al 24% en Sector B."},
            {"rootCause", "Pérdida parcial de continuidad en bus RS-485 o sonda capacitiva descalibrada en Sector B."},
            {"severity", "Alerta"},
            {"status", "Activa"},
            {"recommendation", "Llamar a técnico de instrumentación para revisar cableado y validar humedad con sonda portátil."},
            {"quickActionType", ""},
            {"quickActionLabel", ""}
        };
        incrementErrorStat(QStringLiteral("ERR-SN03"), QStringLiteral("Alerta Sensor Humedad"));
    } else if (type == QStringLiteral("agua")) {
        m_waterCutActive = true;
        for (int i = 0; i < m_greenhouses.size(); ++i) {
            QVariantMap gh = m_greenhouses[i].toMap();
            gh["pumpB1On"] = false;
            QVariantList secs = gh["sectors"].toList();
            for (int s = 0; s < secs.size(); ++s) {
                QVariantMap sec = secs[s].toMap();
                sec["irrigationOn"] = false;
                secs[s] = sec;
            }
            gh["sectors"] = secs;
            m_greenhouses[i] = gh;
        }

        incident = QVariantMap{
            {"id", QStringLiteral("inc-%1").arg(now.toMSecsSinceEpoch())},
            {"code", "ERR-HY04"},
            {"time", nowTime},
            {"date", nowDate},
            {"ghId", "all"},
            {"ghName", "General Finca"},
            {"sectorName", "Acometida Principal"},
            {"type", "Fallo Crítico · Corte General de Agua"},
            {"reason", "Presostato de cabecera sin presión: Bomba B1 bloqueada automáticamente por seguridad (RF-69)."},
            {"rootCause", "Cierre de válvula general de red o nivel mínimo crítico en balsa de riego."},
            {"severity", "Crítica"},
            {"status", "Activa"},
            {"recommendation", "No forzar arranque de bombas. Revisar nivel de balsa y llamar a técnico hidráulico si persiste."},
            {"quickActionType", ""},
            {"quickActionLabel", ""}
        };
        incrementErrorStat(QStringLiteral("ERR-HY04"), QStringLiteral("Corte Suministro Agua"));
    }

    if (!incident.isEmpty()) {
        m_incidents.prepend(incident);
        m_activeEmergency = incident;
        m_activeEmergency["attended"] = false;
        m_emergencyPopupOpen = true;
        playAlarmSound(incident.value("severity").toString() == QStringLiteral("Crítica")
                           ? QStringLiteral("emergency")
                           : QStringLiteral("alert"));
        emit stateChanged();
    }
}

void GreenhouseController::openEmergencyPopup()
{
    if (m_activeEmergency.isEmpty())
        return;
    m_emergencyPopupOpen = true;
    emit stateChanged();
}

void GreenhouseController::closeEmergencyPopup()
{
    m_emergencyPopupOpen = false;
    emit stateChanged();
    notifyToast(QStringLiteral("Aviso cerrado. Interfaz operativa desbloqueada."), QStringLiteral("info"));
}

void GreenhouseController::markEmergencyAttended()
{
    if (m_activeEmergency.isEmpty())
        return;
    m_activeEmergency["attended"] = true;
    m_activeEmergency["status"] = QStringLiteral("En Atención");
    const QString targetId = m_activeEmergency.value("id").toString();

    for (int i = 0; i < m_incidents.size(); ++i) {
        QVariantMap inc = m_incidents[i].toMap();
        if (inc.value("id").toString() == targetId) {
            inc["status"] = QStringLiteral("En Atención");
            m_incidents[i] = inc;
            break;
        }
    }
    emit stateChanged();
    notifyToast(QStringLiteral("Aviso %1 marcado como EN ATENCIÓN.")
                    .arg(m_activeEmergency.value("code").toString()),
                QStringLiteral("warning"));
}

void GreenhouseController::executeEmergencyQuickAction(const QString &actionType)
{
    if (actionType == QStringLiteral("heat_gh2")) {
        QVariantMap gh2 = m_greenhouses[1].toMap();
        gh2["heatingOn"] = true;
        gh2["windowsPct"] = 0;
        m_greenhouses[1] = gh2;
        notifyToast(QStringLiteral("Calefacción activada y ventanas cerradas (0%) en Invernadero 2."),
                    QStringLiteral("success"));
    } else if (actionType == QStringLiteral("pump_b2_gh1")) {
        QVariantMap gh1 = m_greenhouses[0].toMap();
        gh1["pumpB2On"] = true;
        m_greenhouses[0] = gh1;
        notifyToast(QStringLiteral("Bomba de respaldo B2 activada en Invernadero 1."),
                    QStringLiteral("success"));
    }

    if (!m_activeEmergency.isEmpty()) {
        m_activeEmergency["attended"] = true;
        m_activeEmergency["status"] = QStringLiteral("En Atención");
        const QString targetId = m_activeEmergency.value("id").toString();
        for (int i = 0; i < m_incidents.size(); ++i) {
            QVariantMap inc = m_incidents[i].toMap();
            if (inc.value("id").toString() == targetId) {
                inc["status"] = QStringLiteral("En Atención");
                m_incidents[i] = inc;
                break;
            }
        }
    }
    m_emergencyPopupOpen = false;
    emit stateChanged();
}

int GreenhouseController::findGreenhouseIndex(const QString &ghId) const
{
    for (int i = 0; i < m_greenhouses.size(); ++i) {
        if (m_greenhouses[i].toMap().value("id").toString() == ghId)
            return i;
    }
    return -1;
}

void GreenhouseController::setPumpState(const QString &ghId, int pumpNum, bool turnOn)
{
    const int idx = findGreenhouseIndex(ghId);
    if (idx < 0)
        return;

    QVariantMap gh = m_greenhouses[idx].toMap();
    const QString ghName = gh.value("name").toString();

    if (pumpNum == 1) {
        if (turnOn && m_waterCutActive) {
            notifyToast(QStringLiteral("Bomba B1 bloqueada por corte de agua (RF-69)."), QStringLiteral("error"));
            return;
        }
        if (turnOn && gh.value("pumpB1Status").toString() != QStringLiteral("OK")) {
            notifyToast(QStringLiteral("Bomba B1 en estado de avería; utilice Bomba B2 o restablezca."), QStringLiteral("warning"));
            return;
        }
        gh["pumpB1On"] = turnOn;
        m_greenhouses[idx] = gh;
        emit stateChanged();
        notifyToast(QStringLiteral("%1: Bomba B1 %2.").arg(ghName, turnOn ? "On" : "Off"), QStringLiteral("success"));
    } else if (pumpNum == 2) {
        gh["pumpB2On"] = turnOn;
        m_greenhouses[idx] = gh;
        emit stateChanged();
        notifyToast(QStringLiteral("%1: Bomba B2 %2.").arg(ghName, turnOn ? "On" : "Off"), QStringLiteral("success"));
    }
}

void GreenhouseController::setValveState(const QString &ghId, int valveNum, bool openState)
{
    const int idx = findGreenhouseIndex(ghId);
    if (idx < 0)
        return;

    QVariantMap gh = m_greenhouses[idx].toMap();
    if (valveNum == 1)
        gh["valveV1Open"] = openState;
    else if (valveNum == 2)
        gh["valveV2Open"] = openState;

    const bool anyOpen = gh.value("valveV1Open").toBool() || gh.value("valveV2Open").toBool();
    gh["valvesStatus"] = anyOpen ? QStringLiteral("ABIERTAS") : QStringLiteral("CERRADAS");
    m_greenhouses[idx] = gh;
    emit stateChanged();

    notifyToast(QStringLiteral("%1: Válvula V%2 %3.")
                    .arg(gh.value("name").toString())
                    .arg(valveNum)
                    .arg(openState ? "ABIERTA" : "CERRADA"),
                QStringLiteral("success"));
}

void GreenhouseController::setHeatingState(const QString &ghId, bool turnOn)
{
    const int idx = findGreenhouseIndex(ghId);
    if (idx < 0)
        return;

    QVariantMap gh = m_greenhouses[idx].toMap();
    gh["heatingOn"] = turnOn;
    m_greenhouses[idx] = gh;
    emit stateChanged();
    notifyToast(QStringLiteral("%1: Calefacción %2.")
                    .arg(gh.value("name").toString(), turnOn ? "ON" : "OFF"),
                QStringLiteral("success"));
}

void GreenhouseController::updatePctActuator(const QString &ghId, const QString &field, int value)
{
    const int idx = findGreenhouseIndex(ghId);
    if (idx < 0)
        return;

    QVariantMap gh = m_greenhouses[idx].toMap();
    gh[field] = qBound(0, value, 100);
    m_greenhouses[idx] = gh;
    emit stateChanged();
}

QString GreenhouseController::validateCropProfile(double frost, double tmin, double toptmin,
                                                    double toptmax, double tmax,
                                                    double smin, double smax) const
{
    if (!(frost < tmin && tmin <= toptmin && toptmin < toptmax && toptmax < tmax)) {
        return QStringLiteral("Orden incoherente (RF-71): debe cumplirse Helada < Tª Mínima ≤ Óptima Mín < Óptima Máx < Tª Máxima.");
    }
    if (smin >= smax) {
        return QStringLiteral("La humedad mínima del suelo debe ser menor que la humedad máxima.");
    }
    return QString();
}

void GreenhouseController::saveCropProfile(const QString &id, const QString &name,
                                           double frost, double tmin, double toptmin,
                                           double toptmax, double tmax,
                                           int smin, int smax, int rad,
                                           const QString &agro)
{
    const QString err = validateCropProfile(frost, tmin, toptmin, toptmax, tmax, smin, smax);
    if (!err.isEmpty()) {
        notifyToast(err, QStringLiteral("error"));
        return;
    }

    const QString finalId = id.isEmpty()
                                ? QStringLiteral("cp-%1").arg(QDateTime::currentMSecsSinceEpoch())
                                : id;
    const QString cleanName = name.trimmed().isEmpty() ? QStringLiteral("Cultivo Personalizado") : name.trimmed();
    const QString cleanAgro = agro.trimmed().isEmpty() ? QStringLiteral("Perfil agronómico configurado.") : agro.trimmed();

    QVariantMap payload{
        {"id", finalId},
        {"name", cleanName},
        {"frost", frost},
        {"tmin", tmin},
        {"toptmin", toptmin},
        {"toptmax", toptmax},
        {"tmax", tmax},
        {"smin", smin},
        {"smax", smax},
        {"rad", rad},
        {"agro", cleanAgro}
    };

    bool updated = false;
    for (int i = 0; i < m_cropProfiles.size(); ++i) {
        if (m_cropProfiles[i].toMap().value("id").toString() == finalId) {
            m_cropProfiles[i] = payload;
            updated = true;
            break;
        }
    }
    if (!updated) {
        m_cropProfiles.append(payload);
    }

    emit stateChanged();
    notifyToast(QStringLiteral("Perfil \"%1\" guardado.").arg(cleanName), QStringLiteral("success"));
}

void GreenhouseController::saveNewHarvest(const QString &gh, const QString &sector,
                                          const QString &crop, int area,
                                          const QString &start, int estKg, const QString &state)
{
    const QString cleanCrop = crop.trimmed();
    if (cleanCrop.isEmpty())
        return;

    m_harvests.prepend(QVariantMap{
        {"id", QStringLiteral("hv-%1").arg(QDateTime::currentMSecsSinceEpoch())},
        {"gh", gh},
        {"sector", sector},
        {"crop", cleanCrop},
        {"area", area},
        {"start", start},
        {"estKg", estKg},
        {"state", state.isEmpty() ? QStringLiteral("Planificada") : state}
    });
    emit stateChanged();
    notifyToast(QStringLiteral("Cosecha de %1 registrada.").arg(cleanCrop), QStringLiteral("success"));
}

QVariantList GreenhouseController::top5Errors() const
{
    QList<QVariantMap> sorted;
    for (const QVariant &v : m_errorHistoryStats) {
        sorted.append(v.toMap());
    }
    std::sort(sorted.begin(), sorted.end(), [](const QVariantMap &a, const QVariantMap &b) {
        return a.value("count").toInt() > b.value("count").toInt();
    });

    QVariantList result;
    const int limit = qMin(5, sorted.size());
    for (int i = 0; i < limit; ++i) {
        result.append(sorted[i]);
    }
    return result;
}

int GreenhouseController::totalTop5ErrorsCount() const
{
    int total = 0;
    const QVariantList top = top5Errors();
    for (const QVariant &v : top) {
        total += v.toMap().value("count").toInt();
    }
    return total;
}

void GreenhouseController::exportErrorsCSV()
{
    QString dirPath = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    if (dirPath.isEmpty())
        dirPath = QDir::homePath();

    const QString fileName = QStringLiteral("%1/UPV_GCS_Registro_Errores_%2.csv")
                                 .arg(dirPath, QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd_HHmmss")));

    QFile file(fileName);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        notifyToast(QStringLiteral("No se pudo crear el archivo CSV en %1.").arg(dirPath), QStringLiteral("error"));
        return;
    }

    QTextStream out(&file);
    out.setEncoding(QStringConverter::Utf8);
    out << QChar(0xFEFF); // BOM UTF-8 para Excel
    out << "Fecha;Hora;Codigo_Error;Invernadero;Sector;Tipo;Motivo;Causa_Principal;Gravedad;Estado;Recomendacion\n";

    auto esc = [](const QString &s) {
        QString copy = s;
        copy.replace('"', QStringLiteral("\"\""));
        return QStringLiteral("\"%1\"").arg(copy);
    };

    for (const QVariant &v : m_incidents) {
        const QVariantMap inc = v.toMap();
        out << esc(inc.value("date").toString()) << ";"
            << esc(inc.value("time").toString()) << ";"
            << esc(inc.value("code").toString()) << ";"
            << esc(inc.value("ghName").toString()) << ";"
            << esc(inc.value("sectorName").toString()) << ";"
            << esc(inc.value("type").toString()) << ";"
            << esc(inc.value("reason").toString()) << ";"
            << esc(inc.value("rootCause").toString()) << ";"
            << esc(inc.value("severity").toString()) << ";"
            << esc(inc.value("status").toString()) << ";"
            << esc(inc.value("recommendation").toString()) << "\n";
    }
    file.close();

    notifyToast(QStringLiteral("CSV exportado: %1").arg(fileName), QStringLiteral("success"));
}

void GreenhouseController::exportErrorsJSON()
{
    QString dirPath = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
    if (dirPath.isEmpty())
        dirPath = QDir::homePath();

    const QString fileName = QStringLiteral("%1/UPV_GCS_Analisis_Errores_%2.json")
                                 .arg(dirPath, QDateTime::currentDateTime().toString(QStringLiteral("yyyy-MM-dd_HHmmss")));

    QJsonObject root;
    root["sistema"] = QStringLiteral("UPV DSIC | GCS - Control de Invernaderos");
    root["fechaExportacion"] = QDateTime::currentDateTime().toString(Qt::ISODate);
    root["top5Errores"] = QJsonArray::fromVariantList(top5Errors());
    root["registroDetallado"] = QJsonArray::fromVariantList(m_incidents);

    QFile file(fileName);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        notifyToast(QStringLiteral("No se pudo exportar el archivo JSON."), QStringLiteral("error"));
        return;
    }

    file.write(QJsonDocument(root).toJson(QJsonDocument::Indented));
    file.close();

    notifyToast(QStringLiteral("JSON exportado: %1").arg(fileName), QStringLiteral("success"));
}

void GreenhouseController::notifyToast(const QString &message, const QString &type)
{
    if (!m_notificationsEnabled && type == QStringLiteral("info"))
        return;
    emit toastRequested(message, type);
}

void GreenhouseController::deleteUser(const QString &userId) {
    if (m_currentUser.value("id").toString() == userId) {
        notifyToast(m_lang == "en"
                        ? QStringLiteral("You cannot delete the active user.")
                        : QStringLiteral("No puedes eliminar el usuario activo."),
                    QStringLiteral("warning"));
        return;
    }
    for (int i = 0; i < m_users.size(); ++i) {
        if (m_users[i].toMap().value("id").toString() == userId) {
            m_users.removeAt(i);
            emit stateChanged();
            notifyToast(m_lang == "en" ? "User deleted." : "Usuario eliminado.", "success");
            return;
        }
    }
}

void GreenhouseController::deleteCropProfile(const QString &profileId) {
    for (int i = 0; i < m_cropProfiles.size(); ++i) {
        if (m_cropProfiles[i].toMap().value("id").toString() == profileId) {
            m_cropProfiles.removeAt(i);
            emit stateChanged();
            notifyToast(m_lang == "en" ? "Crop profile deleted." : "Perfil de cultivo eliminado.", "success");
            return;
        }
    }
}

void GreenhouseController::deleteHarvest(const QString &harvestId) {
    for (int i = 0; i < m_harvests.size(); ++i) {
        if (m_harvests[i].toMap().value("id").toString() == harvestId) {
            m_harvests.removeAt(i);
            emit stateChanged();
            notifyToast(m_lang == "en" ? "Harvest deleted." : "Cosecha eliminada.", "success");
            return;
        }
    }
}

void GreenhouseController::updateHarvest(const QString &id, const QString &gh, const QString &sector,
                                         const QString &crop, int area, int estKg,
                                         const QString &state)
{
    const QString cleanCrop = crop.trimmed();
    if (id.isEmpty() || cleanCrop.isEmpty())
        return;

    for (int i = 0; i < m_harvests.size(); ++i) {
        QVariantMap h = m_harvests[i].toMap();
        if (h.value("id").toString() == id) {
            h["gh"] = gh;
            h["sector"] = sector;
            h["crop"] = cleanCrop;
            h["area"] = area;
            h["estKg"] = estKg;
            h["state"] = state.isEmpty() ? QStringLiteral("Planificada") : state;
            m_harvests[i] = h;
            emit stateChanged();
            notifyToast(QStringLiteral("Cosecha de %1 actualizada.").arg(cleanCrop), QStringLiteral("success"));
            return;
        }
    }
}