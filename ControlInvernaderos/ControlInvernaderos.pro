QT += quick quickcontrols2 multimedia

CONFIG += c++17

SOURCES += \
    main.cpp \
    greenhousecontroller.cpp

HEADERS += \
    greenhousecontroller.h

RESOURCES += \
    qml.qrc

# Reglas de despliegue por defecto
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target
