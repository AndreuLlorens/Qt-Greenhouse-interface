/****************************************************************************
** Meta object code from reading C++ file 'greenhousecontroller.h'
**
** Created by: The Qt Meta Object Compiler version 69 (Qt 6.12.1)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../../greenhousecontroller.h"
#include <QtCore/qmetatype.h>

#include <QtCore/qtmochelpers.h>

#include <memory>


#include <QtCore/qxptype_traits.h>
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'greenhousecontroller.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 69
#error "This file was generated using the moc from 6.12.1. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

#ifndef Q_CONSTINIT
#define Q_CONSTINIT
#endif

QT_WARNING_PUSH
QT_WARNING_DISABLE_DEPRECATED
QT_WARNING_DISABLE_GCC("-Wuseless-cast")
namespace {
struct qt_meta_tag_ZN20GreenhouseControllerE_t {};
} // unnamed namespace

template <> constexpr inline auto GreenhouseController::qt_create_metaobjectdata<qt_meta_tag_ZN20GreenhouseControllerE_t>()
{
    namespace QMC = QtMocConstants;
    QtMocHelpers::StringRefStorage qt_stringData {
        "GreenhouseController",
        "stateChanged",
        "",
        "clockChanged",
        "toastRequested",
        "message",
        "toastType",
        "historyDataUpdated",
        "onClockTick",
        "onSimulationTick",
        "trText",
        "key",
        "fmtTemp",
        "tempC",
        "convertTempValue",
        "navigateTo",
        "viewName",
        "openGreenhouseDetail",
        "ghId",
        "selectGreenhouse",
        "togglePanelMode",
        "setLang",
        "newLang",
        "setTempUnit",
        "unit",
        "setAlarmVolume",
        "vol",
        "setHighContrast",
        "enabled",
        "setNotificationsEnabled",
        "playAlarmSound",
        "kind",
        "switchUser",
        "userId",
        "registerUser",
        "name",
        "role",
        "toggleLiveSimulation",
        "simulateFault",
        "type",
        "openEmergencyPopup",
        "closeEmergencyPopup",
        "markEmergencyAttended",
        "executeEmergencyQuickAction",
        "actionType",
        "setPumpState",
        "pumpNum",
        "turnOn",
        "setValveState",
        "valveNum",
        "openState",
        "setHeatingState",
        "updatePctActuator",
        "field",
        "value",
        "validateCropProfile",
        "frost",
        "tmin",
        "toptmin",
        "toptmax",
        "tmax",
        "smin",
        "smax",
        "saveCropProfile",
        "id",
        "rad",
        "agro",
        "saveNewHarvest",
        "gh",
        "sector",
        "crop",
        "area",
        "start",
        "estKg",
        "top5Errors",
        "QVariantList",
        "totalTop5ErrorsCount",
        "exportErrorsCSV",
        "exportErrorsJSON",
        "currentView",
        "selectedGhId",
        "panelMode",
        "lang",
        "tempUnit",
        "alarmVolume",
        "highContrast",
        "notificationsEnabled",
        "waterCutActive",
        "liveSimRunning",
        "clockTime",
        "clockDate",
        "exteriorTempC",
        "exteriorHumidity",
        "currentUser",
        "QVariantMap",
        "users",
        "greenhouses",
        "incidents",
        "historySeries",
        "errorHistoryStats",
        "cropProfiles",
        "harvests",
        "activeEmergency",
        "hasActiveEmergency",
        "emergencyPopupOpen",
        "unresolvedIncidentCount"
    };

    QtMocHelpers::UintData qt_methods {
        // Signal 'stateChanged'
        QtMocHelpers::SignalData<void()>(1, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'clockChanged'
        QtMocHelpers::SignalData<void()>(3, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'toastRequested'
        QtMocHelpers::SignalData<void(const QString &, const QString &)>(4, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 5 }, { QMetaType::QString, 6 },
        }}),
        // Signal 'historyDataUpdated'
        QtMocHelpers::SignalData<void()>(7, 2, QMC::AccessPublic, QMetaType::Void),
        // Slot 'onClockTick'
        QtMocHelpers::SlotData<void()>(8, 2, QMC::AccessPrivate, QMetaType::Void),
        // Slot 'onSimulationTick'
        QtMocHelpers::SlotData<void()>(9, 2, QMC::AccessPrivate, QMetaType::Void),
        // Method 'trText'
        QtMocHelpers::MethodData<QString(const QString &) const>(10, 2, QMC::AccessPublic, QMetaType::QString, {{
            { QMetaType::QString, 11 },
        }}),
        // Method 'fmtTemp'
        QtMocHelpers::MethodData<QString(double) const>(12, 2, QMC::AccessPublic, QMetaType::QString, {{
            { QMetaType::Double, 13 },
        }}),
        // Method 'convertTempValue'
        QtMocHelpers::MethodData<double(double) const>(14, 2, QMC::AccessPublic, QMetaType::Double, {{
            { QMetaType::Double, 13 },
        }}),
        // Method 'navigateTo'
        QtMocHelpers::MethodData<void(const QString &)>(15, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 16 },
        }}),
        // Method 'openGreenhouseDetail'
        QtMocHelpers::MethodData<void(const QString &)>(17, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 },
        }}),
        // Method 'selectGreenhouse'
        QtMocHelpers::MethodData<void(const QString &)>(19, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 },
        }}),
        // Method 'togglePanelMode'
        QtMocHelpers::MethodData<void()>(20, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'setLang'
        QtMocHelpers::MethodData<void(const QString &)>(21, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 22 },
        }}),
        // Method 'setTempUnit'
        QtMocHelpers::MethodData<void(const QString &)>(23, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 24 },
        }}),
        // Method 'setAlarmVolume'
        QtMocHelpers::MethodData<void(int)>(25, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 26 },
        }}),
        // Method 'setHighContrast'
        QtMocHelpers::MethodData<void(bool)>(27, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Bool, 28 },
        }}),
        // Method 'setNotificationsEnabled'
        QtMocHelpers::MethodData<void(bool)>(29, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Bool, 28 },
        }}),
        // Method 'playAlarmSound'
        QtMocHelpers::MethodData<void(const QString &)>(30, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 31 },
        }}),
        // Method 'switchUser'
        QtMocHelpers::MethodData<void(const QString &)>(32, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 33 },
        }}),
        // Method 'registerUser'
        QtMocHelpers::MethodData<void(const QString &, const QString &)>(34, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 35 }, { QMetaType::QString, 36 },
        }}),
        // Method 'toggleLiveSimulation'
        QtMocHelpers::MethodData<void()>(37, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'simulateFault'
        QtMocHelpers::MethodData<void(const QString &)>(38, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 39 },
        }}),
        // Method 'openEmergencyPopup'
        QtMocHelpers::MethodData<void()>(40, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'closeEmergencyPopup'
        QtMocHelpers::MethodData<void()>(41, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'markEmergencyAttended'
        QtMocHelpers::MethodData<void()>(42, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'executeEmergencyQuickAction'
        QtMocHelpers::MethodData<void(const QString &)>(43, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 44 },
        }}),
        // Method 'setPumpState'
        QtMocHelpers::MethodData<void(const QString &, int, bool)>(45, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 }, { QMetaType::Int, 46 }, { QMetaType::Bool, 47 },
        }}),
        // Method 'setValveState'
        QtMocHelpers::MethodData<void(const QString &, int, bool)>(48, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 }, { QMetaType::Int, 49 }, { QMetaType::Bool, 50 },
        }}),
        // Method 'setHeatingState'
        QtMocHelpers::MethodData<void(const QString &, bool)>(51, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 }, { QMetaType::Bool, 47 },
        }}),
        // Method 'updatePctActuator'
        QtMocHelpers::MethodData<void(const QString &, const QString &, int)>(52, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 }, { QMetaType::QString, 53 }, { QMetaType::Int, 54 },
        }}),
        // Method 'validateCropProfile'
        QtMocHelpers::MethodData<QString(double, double, double, double, double, double, double) const>(55, 2, QMC::AccessPublic, QMetaType::QString, {{
            { QMetaType::Double, 56 }, { QMetaType::Double, 57 }, { QMetaType::Double, 58 }, { QMetaType::Double, 59 },
            { QMetaType::Double, 60 }, { QMetaType::Double, 61 }, { QMetaType::Double, 62 },
        }}),
        // Method 'saveCropProfile'
        QtMocHelpers::MethodData<void(const QString &, const QString &, double, double, double, double, double, int, int, int, const QString &)>(63, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 64 }, { QMetaType::QString, 35 }, { QMetaType::Double, 56 }, { QMetaType::Double, 57 },
            { QMetaType::Double, 58 }, { QMetaType::Double, 59 }, { QMetaType::Double, 60 }, { QMetaType::Int, 61 },
            { QMetaType::Int, 62 }, { QMetaType::Int, 65 }, { QMetaType::QString, 66 },
        }}),
        // Method 'saveNewHarvest'
        QtMocHelpers::MethodData<void(const QString &, const QString &, const QString &, int, const QString &, int)>(67, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 68 }, { QMetaType::QString, 69 }, { QMetaType::QString, 70 }, { QMetaType::Int, 71 },
            { QMetaType::QString, 72 }, { QMetaType::Int, 73 },
        }}),
        // Method 'top5Errors'
        QtMocHelpers::MethodData<QVariantList() const>(74, 2, QMC::AccessPublic, 0x80000000 | 75),
        // Method 'totalTop5ErrorsCount'
        QtMocHelpers::MethodData<int() const>(76, 2, QMC::AccessPublic, QMetaType::Int),
        // Method 'exportErrorsCSV'
        QtMocHelpers::MethodData<void()>(77, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'exportErrorsJSON'
        QtMocHelpers::MethodData<void()>(78, 2, QMC::AccessPublic, QMetaType::Void),
    };
    QtMocHelpers::UintData qt_properties {
        // property 'currentView'
        QtMocHelpers::PropertyData<QString>(79, QMetaType::QString, QMC::DefaultPropertyFlags, 0),
        // property 'selectedGhId'
        QtMocHelpers::PropertyData<QString>(80, QMetaType::QString, QMC::DefaultPropertyFlags, 0),
        // property 'panelMode'
        QtMocHelpers::PropertyData<bool>(81, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'lang'
        QtMocHelpers::PropertyData<QString>(82, QMetaType::QString, QMC::DefaultPropertyFlags, 0),
        // property 'tempUnit'
        QtMocHelpers::PropertyData<QString>(83, QMetaType::QString, QMC::DefaultPropertyFlags, 0),
        // property 'alarmVolume'
        QtMocHelpers::PropertyData<int>(84, QMetaType::Int, QMC::DefaultPropertyFlags, 0),
        // property 'highContrast'
        QtMocHelpers::PropertyData<bool>(85, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'notificationsEnabled'
        QtMocHelpers::PropertyData<bool>(86, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'waterCutActive'
        QtMocHelpers::PropertyData<bool>(87, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'liveSimRunning'
        QtMocHelpers::PropertyData<bool>(88, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'clockTime'
        QtMocHelpers::PropertyData<QString>(89, QMetaType::QString, QMC::DefaultPropertyFlags, 1),
        // property 'clockDate'
        QtMocHelpers::PropertyData<QString>(90, QMetaType::QString, QMC::DefaultPropertyFlags, 1),
        // property 'exteriorTempC'
        QtMocHelpers::PropertyData<double>(91, QMetaType::Double, QMC::DefaultPropertyFlags, 0),
        // property 'exteriorHumidity'
        QtMocHelpers::PropertyData<int>(92, QMetaType::Int, QMC::DefaultPropertyFlags, 0),
        // property 'currentUser'
        QtMocHelpers::PropertyData<QVariantMap>(93, 0x80000000 | 94, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'users'
        QtMocHelpers::PropertyData<QVariantList>(95, 0x80000000 | 75, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'greenhouses'
        QtMocHelpers::PropertyData<QVariantList>(96, 0x80000000 | 75, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'incidents'
        QtMocHelpers::PropertyData<QVariantList>(97, 0x80000000 | 75, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'historySeries'
        QtMocHelpers::PropertyData<QVariantList>(98, 0x80000000 | 75, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'errorHistoryStats'
        QtMocHelpers::PropertyData<QVariantList>(99, 0x80000000 | 75, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'cropProfiles'
        QtMocHelpers::PropertyData<QVariantList>(100, 0x80000000 | 75, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'harvests'
        QtMocHelpers::PropertyData<QVariantList>(101, 0x80000000 | 75, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'activeEmergency'
        QtMocHelpers::PropertyData<QVariantMap>(102, 0x80000000 | 94, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'hasActiveEmergency'
        QtMocHelpers::PropertyData<bool>(103, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'emergencyPopupOpen'
        QtMocHelpers::PropertyData<bool>(104, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'unresolvedIncidentCount'
        QtMocHelpers::PropertyData<int>(105, QMetaType::Int, QMC::DefaultPropertyFlags, 0),
    };
    QtMocHelpers::UintData qt_enums {
    };
    return QtMocHelpers::metaObjectData<GreenhouseController, qt_meta_tag_ZN20GreenhouseControllerE_t>(QMC::MetaObjectFlag{}, qt_stringData,
            qt_methods, qt_properties, qt_enums);
}
Q_CONSTINIT const QMetaObject GreenhouseController::staticMetaObject = { {
    QMetaObject::SuperData::link<QObject::staticMetaObject>(),
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN20GreenhouseControllerE_t>.stringdata,
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN20GreenhouseControllerE_t>.data,
    qt_static_metacall,
    nullptr,
    qt_staticMetaObjectRelocatingContent<qt_meta_tag_ZN20GreenhouseControllerE_t>.metaTypes,
    nullptr
} };

void GreenhouseController::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    auto *_t = static_cast<GreenhouseController *>(_o);
    if (_c == QMetaObject::InvokeMetaMethod) {
        switch (_id) {
        case 0: _t->stateChanged(); break;
        case 1: _t->clockChanged(); break;
        case 2: _t->toastRequested((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2]))); break;
        case 3: _t->historyDataUpdated(); break;
        case 4: _t->onClockTick(); break;
        case 5: _t->onSimulationTick(); break;
        case 6: { QString _r = _t->trText((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])));
            if (_a[0]) *reinterpret_cast<QString*>(_a[0]) = std::move(_r); }  break;
        case 7: { QString _r = _t->fmtTemp((*reinterpret_cast<std::add_pointer_t<double>>(_a[1])));
            if (_a[0]) *reinterpret_cast<QString*>(_a[0]) = std::move(_r); }  break;
        case 8: { double _r = _t->convertTempValue((*reinterpret_cast<std::add_pointer_t<double>>(_a[1])));
            if (_a[0]) *reinterpret_cast<double*>(_a[0]) = std::move(_r); }  break;
        case 9: _t->navigateTo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 10: _t->openGreenhouseDetail((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 11: _t->selectGreenhouse((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 12: _t->togglePanelMode(); break;
        case 13: _t->setLang((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 14: _t->setTempUnit((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 15: _t->setAlarmVolume((*reinterpret_cast<std::add_pointer_t<int>>(_a[1]))); break;
        case 16: _t->setHighContrast((*reinterpret_cast<std::add_pointer_t<bool>>(_a[1]))); break;
        case 17: _t->setNotificationsEnabled((*reinterpret_cast<std::add_pointer_t<bool>>(_a[1]))); break;
        case 18: _t->playAlarmSound((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 19: _t->switchUser((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 20: _t->registerUser((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2]))); break;
        case 21: _t->toggleLiveSimulation(); break;
        case 22: _t->simulateFault((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 23: _t->openEmergencyPopup(); break;
        case 24: _t->closeEmergencyPopup(); break;
        case 25: _t->markEmergencyAttended(); break;
        case 26: _t->executeEmergencyQuickAction((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 27: _t->setPumpState((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[3]))); break;
        case 28: _t->setValveState((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[3]))); break;
        case 29: _t->setHeatingState((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[2]))); break;
        case 30: _t->updatePctActuator((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[3]))); break;
        case 31: { QString _r = _t->validateCropProfile((*reinterpret_cast<std::add_pointer_t<double>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[3])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[4])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[5])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[6])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[7])));
            if (_a[0]) *reinterpret_cast<QString*>(_a[0]) = std::move(_r); }  break;
        case 32: _t->saveCropProfile((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[3])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[4])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[5])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[6])),(*reinterpret_cast<std::add_pointer_t<double>>(_a[7])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[8])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[9])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[10])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[11]))); break;
        case 33: _t->saveNewHarvest((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[4])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[5])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[6]))); break;
        case 34: { QVariantList _r = _t->top5Errors();
            if (_a[0]) *reinterpret_cast<QVariantList*>(_a[0]) = std::move(_r); }  break;
        case 35: { int _r = _t->totalTop5ErrorsCount();
            if (_a[0]) *reinterpret_cast<int*>(_a[0]) = std::move(_r); }  break;
        case 36: _t->exportErrorsCSV(); break;
        case 37: _t->exportErrorsJSON(); break;
        default: ;
        }
    }
    if (_c == QMetaObject::IndexOfMethod) {
        if (QtMocHelpers::indexOfMethod<void (GreenhouseController::*)()>(_a, &GreenhouseController::stateChanged, 0))
            return;
        if (QtMocHelpers::indexOfMethod<void (GreenhouseController::*)()>(_a, &GreenhouseController::clockChanged, 1))
            return;
        if (QtMocHelpers::indexOfMethod<void (GreenhouseController::*)(const QString & , const QString & )>(_a, &GreenhouseController::toastRequested, 2))
            return;
        if (QtMocHelpers::indexOfMethod<void (GreenhouseController::*)()>(_a, &GreenhouseController::historyDataUpdated, 3))
            return;
    }
    if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast<QString*>(_v) = _t->currentView(); break;
        case 1: *reinterpret_cast<QString*>(_v) = _t->selectedGhId(); break;
        case 2: *reinterpret_cast<bool*>(_v) = _t->panelMode(); break;
        case 3: *reinterpret_cast<QString*>(_v) = _t->lang(); break;
        case 4: *reinterpret_cast<QString*>(_v) = _t->tempUnit(); break;
        case 5: *reinterpret_cast<int*>(_v) = _t->alarmVolume(); break;
        case 6: *reinterpret_cast<bool*>(_v) = _t->highContrast(); break;
        case 7: *reinterpret_cast<bool*>(_v) = _t->notificationsEnabled(); break;
        case 8: *reinterpret_cast<bool*>(_v) = _t->waterCutActive(); break;
        case 9: *reinterpret_cast<bool*>(_v) = _t->liveSimRunning(); break;
        case 10: *reinterpret_cast<QString*>(_v) = _t->clockTime(); break;
        case 11: *reinterpret_cast<QString*>(_v) = _t->clockDate(); break;
        case 12: *reinterpret_cast<double*>(_v) = _t->exteriorTempC(); break;
        case 13: *reinterpret_cast<int*>(_v) = _t->exteriorHumidity(); break;
        case 14: *reinterpret_cast<QVariantMap*>(_v) = _t->currentUser(); break;
        case 15: *reinterpret_cast<QVariantList*>(_v) = _t->users(); break;
        case 16: *reinterpret_cast<QVariantList*>(_v) = _t->greenhouses(); break;
        case 17: *reinterpret_cast<QVariantList*>(_v) = _t->incidents(); break;
        case 18: *reinterpret_cast<QVariantList*>(_v) = _t->historySeries(); break;
        case 19: *reinterpret_cast<QVariantList*>(_v) = _t->errorHistoryStats(); break;
        case 20: *reinterpret_cast<QVariantList*>(_v) = _t->cropProfiles(); break;
        case 21: *reinterpret_cast<QVariantList*>(_v) = _t->harvests(); break;
        case 22: *reinterpret_cast<QVariantMap*>(_v) = _t->activeEmergency(); break;
        case 23: *reinterpret_cast<bool*>(_v) = _t->hasActiveEmergency(); break;
        case 24: *reinterpret_cast<bool*>(_v) = _t->emergencyPopupOpen(); break;
        case 25: *reinterpret_cast<int*>(_v) = _t->unresolvedIncidentCount(); break;
        default: break;
        }
    }
}

const QMetaObject *GreenhouseController::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->dynamicMetaObject() : &staticMetaObject;
}

void *GreenhouseController::qt_metacast(const char *_clname)
{
    if (!_clname) return nullptr;
    if (!strcmp(_clname, qt_staticMetaObjectStaticContent<qt_meta_tag_ZN20GreenhouseControllerE_t>.strings))
        return static_cast<void*>(this);
    return QObject::qt_metacast(_clname);
}

int GreenhouseController::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 38)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 38;
    }
    if (_c == QMetaObject::RegisterMethodArgumentMetaType) {
        if (_id < 38)
            *reinterpret_cast<QMetaType *>(_a[0]) = QMetaType();
        _id -= 38;
    }
    if (_c == QMetaObject::ReadProperty || _c == QMetaObject::WriteProperty
            || _c == QMetaObject::ResetProperty || _c == QMetaObject::BindableProperty
            || _c == QMetaObject::RegisterPropertyMetaType) {
        qt_static_metacall(this, _c, _id, _a);
        _id -= 26;
    }
    return _id;
}

// SIGNAL 0
void GreenhouseController::stateChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 0, nullptr);
}

// SIGNAL 1
void GreenhouseController::clockChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 1, nullptr);
}

// SIGNAL 2
void GreenhouseController::toastRequested(const QString & _t1, const QString & _t2)
{
    QMetaObject::activate<void>(this, &staticMetaObject, 2, nullptr, _t1, _t2);
}

// SIGNAL 3
void GreenhouseController::historyDataUpdated()
{
    QMetaObject::activate(this, &staticMetaObject, 3, nullptr);
}
QT_WARNING_POP
