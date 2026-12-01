#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "Simulator.h"
int main(int argc, char **argv) {
    QGuiApplication app(argc, argv);
    Simulator sim;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("sim", &sim);
    engine.load(QUrl("qrc:/Invernadero/Main.qml"));
    if (engine.rootObjects().isEmpty()) return -1;
    return app.exec();
}
