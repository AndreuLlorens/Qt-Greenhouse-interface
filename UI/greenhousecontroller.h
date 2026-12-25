#ifndef GREENHOUSECONTROLLER_H
#define GREENHOUSECONTROLLER_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QVariantMap>
#include <QTimer>
#include <QSoundEffect>

class GreenhouseController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QString currentView READ currentView NOTIFY stateChanged)
    Q_PROPERTY(QString selectedGhId READ selectedGhId NOTIFY stateChanged)
    Q_PROPERTY(bool panelMode READ panelMode NOTIFY stateChanged)
    Q_PROPERTY(QString lang READ lang NOTIFY stateChanged)
    Q_PROPERTY(QString tempUnit READ tempUnit NOTIFY stateChanged)
    Q_PROPERTY(int alarmVolume READ alarmVolume NOTIFY stateChanged)
    Q_PROPERTY(bool highContrast READ highContrast NOTIFY stateChanged)
    Q_PROPERTY(bool notificationsEnabled READ notificationsEnabled NOTIFY stateChanged)
    Q_PROPERTY(bool waterCutActive READ waterCutActive NOTIFY stateChanged)
    Q_PROPERTY(bool liveSimRunning READ liveSimRunning NOTIFY stateChanged)

    Q_PROPERTY(QString clockTime READ clockTime NOTIFY clockChanged)
    Q_PROPERTY(QString clockDate READ clockDate NOTIFY clockChanged)

    Q_PROPERTY(double exteriorTempC READ exteriorTempC NOTIFY stateChanged)
    Q_PROPERTY(int exteriorHumidity READ exteriorHumidity NOTIFY stateChanged)

    Q_PROPERTY(QVariantMap currentUser READ currentUser NOTIFY stateChanged)
    Q_PROPERTY(QVariantList users READ users NOTIFY stateChanged)
    Q_PROPERTY(QVariantList greenhouses READ greenhouses NOTIFY stateChanged)
    Q_PROPERTY(QVariantList incidents READ incidents NOTIFY stateChanged)
    Q_PROPERTY(QVariantList historySeries READ historySeries NOTIFY stateChanged)
    Q_PROPERTY(QVariantList errorHistoryStats READ errorHistoryStats NOTIFY stateChanged)
    Q_PROPERTY(QVariantList cropProfiles READ cropProfiles NOTIFY stateChanged)
    Q_PROPERTY(QVariantList harvests READ harvests NOTIFY stateChanged)

    Q_PROPERTY(QVariantMap activeEmergency READ activeEmergency NOTIFY stateChanged)
    Q_PROPERTY(bool hasActiveEmergency READ hasActiveEmergency NOTIFY stateChanged)
    Q_PROPERTY(bool emergencyPopupOpen READ emergencyPopupOpen NOTIFY stateChanged)
    Q_PROPERTY(int unresolvedIncidentCount READ unresolvedIncidentCount NOTIFY stateChanged)

public:
    explicit GreenhouseController(QObject *parent = nullptr);

    QString currentView() const { return m_currentView; }
    QString selectedGhId() const { return m_selectedGhId; }
    bool panelMode() const { return m_panelMode; }
    QString lang() const { return m_lang; }
    QString tempUnit() const { return m_tempUnit; }
    int alarmVolume() const { return m_alarmVolume; }
    bool highContrast() const { return m_highContrast; }
    bool notificationsEnabled() const { return m_notificationsEnabled; }
    bool waterCutActive() const { return m_waterCutActive; }
    bool liveSimRunning() const { return m_liveSimRunning; }

    QString clockTime() const { return m_clockTime; }
    QString clockDate() const { return m_clockDate; }

    double exteriorTempC() const { return m_exteriorTempC; }
    int exteriorHumidity() const { return m_exteriorHumidity; }

    QVariantMap currentUser() const { return m_currentUser; }
    QVariantList users() const { return m_users; }
    QVariantList greenhouses() const { return m_greenhouses; }
    QVariantList incidents() const { return m_incidents; }
    QVariantList historySeries() const { return m_historySeries; }
    QVariantList errorHistoryStats() const { return m_errorHistoryStats; }
    QVariantList cropProfiles() const { return m_cropProfiles; }
    QVariantList harvests() const { return m_harvests; }

    QVariantMap activeEmergency() const { return m_activeEmergency; }
    bool hasActiveEmergency() const { return !m_activeEmergency.isEmpty(); }
    bool emergencyPopupOpen() const { return m_emergencyPopupOpen; }
    int unresolvedIncidentCount() const;

    // Traducción y formateo
    Q_INVOKABLE QString trText(const QString &key) const;
    Q_INVOKABLE QString fmtTemp(double tempC) const;
    Q_INVOKABLE double convertTempValue(double tempC) const;

    // Navegación y configuración
    Q_INVOKABLE void navigateTo(const QString &viewName);
    Q_INVOKABLE void openGreenhouseDetail(const QString &ghId);
    Q_INVOKABLE void selectGreenhouse(const QString &ghId);
    Q_INVOKABLE void togglePanelMode();
    Q_INVOKABLE void setLang(const QString &newLang);
    Q_INVOKABLE void setTempUnit(const QString &unit);
    Q_INVOKABLE void setAlarmVolume(int vol);
    Q_INVOKABLE void setHighContrast(bool enabled);
    Q_INVOKABLE void setNotificationsEnabled(bool enabled);
    Q_INVOKABLE void playAlarmSound(const QString &kind);

    // Usuarios y sesión
    Q_INVOKABLE void switchUser(const QString &userId);
    Q_INVOKABLE void registerUser(const QString &name, const QString &role);

    // Simulación y fallos
    Q_INVOKABLE void toggleLiveSimulation();
    Q_INVOKABLE void simulateFault(const QString &type);
    Q_INVOKABLE void openEmergencyPopup();
    Q_INVOKABLE void closeEmergencyPopup();
    Q_INVOKABLE void markEmergencyAttended();
    Q_INVOKABLE void executeEmergencyQuickAction(const QString &actionType);

    // Control manual de actuadores
    Q_INVOKABLE void setPumpState(const QString &ghId, int pumpNum, bool turnOn);
    Q_INVOKABLE void setValveState(const QString &ghId, int valveNum, bool openState);
    Q_INVOKABLE void setHeatingState(const QString &ghId, bool turnOn);
    Q_INVOKABLE void updatePctActuator(const QString &ghId, const QString &field, int value);

    // Perfiles de cultivo (RF-71) y cosechas
    Q_INVOKABLE QString validateCropProfile(double frost, double tmin, double toptmin,
                                            double toptmax, double tmax,
                                            double smin, double smax) const;
    Q_INVOKABLE void saveCropProfile(const QString &id, const QString &name,
                                     double frost, double tmin, double toptmin,
                                     double toptmax, double tmax,
                                     int smin, int smax, int rad,
                                     const QString &agro);
    Q_INVOKABLE void saveNewHarvest(const QString &gh, const QString &sector,
                                    const QString &crop, int area,
                                    const QString &start, int estKg, const QString &state = QStringLiteral("Planificada"));

    Q_INVOKABLE void updateHarvest(const QString &id, const QString &gh, const QString &sector,
                                   const QString &crop, int area, int estKg,
                                   const QString &state);

    // Estadísticas y exportación
    Q_INVOKABLE QVariantList top5Errors() const;
    Q_INVOKABLE int totalTop5ErrorsCount() const;
    Q_INVOKABLE void exportErrorsCSV();
    Q_INVOKABLE void exportErrorsJSON();

    Q_INVOKABLE void deleteUser(const QString &userId);
    Q_INVOKABLE void deleteCropProfile(const QString &profileId);
    Q_INVOKABLE void deleteHarvest(const QString &harvestId);

signals:
    void stateChanged();
    void clockChanged();
    void toastRequested(const QString &message, const QString &toastType);
    void historyDataUpdated();

private slots:
    void onClockTick();
    void onSimulationTick();

private:
    void initInitialData();
    void incrementErrorStat(const QString &code, const QString &label);
    int findGreenhouseIndex(const QString &ghId) const;
    void notifyToast(const QString &message, const QString &type = QStringLiteral("info"));

    QString m_currentView = QStringLiteral("nexo");
    QString m_selectedGhId = QStringLiteral("gh1");
    bool m_panelMode = false;
    QString m_lang = QStringLiteral("es");
    QString m_tempUnit = QStringLiteral("C");
    int m_alarmVolume = 70;
    bool m_highContrast = false;
    bool m_notificationsEnabled = true;
    bool m_waterCutActive = false;
    bool m_liveSimRunning = true;
    int m_simTickCount = 0;

    QString m_clockTime;
    QString m_clockDate;

    double m_exteriorTempC = 16.2;
    int m_exteriorHumidity = 52;

    QVariantMap m_currentUser;
    QVariantList m_users;
    QVariantList m_greenhouses;
    QVariantList m_incidents;
    QVariantList m_historySeries;
    QVariantList m_errorHistoryStats;
    QVariantList m_cropProfiles;
    QVariantList m_harvests;

    QVariantMap m_activeEmergency;
    bool m_emergencyPopupOpen = false;

    QTimer m_clockTimer;
    QTimer m_simTimer;

    QSoundEffect m_alarmSound;
};

#endif // GREENHOUSECONTROLLER_H
