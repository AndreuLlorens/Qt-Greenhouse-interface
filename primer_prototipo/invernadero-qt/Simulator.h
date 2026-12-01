#pragma once
#include <QObject>
#include <QTimer>
#include <QVariantList>
#include <QVariantMap>
#include <QRandomGenerator>
#include <QtMath>

// Simulador de 3 invernaderos. Fallos: helada, bomba, sensor, agua.
class Simulator : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList greenhouses READ greenhouses NOTIFY changed)
public:
    explicit Simulator(QObject *parent = nullptr) : QObject(parent) {
        for (int i = 0; i < 3; ++i) { G g; g.crop = (i == 1) ? "Pimiento" : "Tomate"; m_g.append(g); }
        connect(&m_t, &QTimer::timeout, this, &Simulator::tick);
        m_t.start(1000);
    }
    QVariantList greenhouses() const {
        QVariantList out;
        for (int i = 0; i < m_g.size(); ++i) {
            const G &g = m_g[i];
            QVariantMap m;
            m["name"] = QString("Invernadero %1").arg(i + 1);
            m["crop"] = g.crop;  m["fault"] = g.fault;
            m["tin"] = g.fault == "sensor" ? QVariant() : QVariant(g.tin);
            m["hin"] = g.hin; m["tout"] = g.tout; m["hout"] = g.hout; m["rad"] = g.rad;
            m["soil"] = (g.soil[0] + g.soil[1] + g.soil[2]) / 3;
            m["pump"] = g.pump; m["valve"] = g.valve; m["win"] = g.win;
            m["heat"] = g.heat; m["shade"] = g.shade;
            QString lvl = "ok", msg = "Sin incidencias";
            if (g.fault == "helada" || g.tin < 3) { lvl = "crit"; msg = "¡RIESGO DE HELADA!"; }
            else if (g.fault == "bomba") { lvl = "warn"; msg = "Bomba averiada"; }
            else if (g.fault == "agua")  { lvl = "warn"; msg = "Corte de agua"; }
            else if (g.fault == "sensor"){ lvl = "warn"; msg = "Sensor sin datos"; }
            m["level"] = lvl; m["msg"] = msg;
            out << m;
        }
        return out;
    }
    Q_INVOKABLE void setFault(int i, const QString &f) {
        if (i < 0 || i >= m_g.size()) return;
        m_g[i].fault = (f == "ninguno") ? "" : f; emit changed();
    }
signals:
    void changed();
private:
    struct G {
        QString crop, fault;
        double tin = 22, hin = 65, tout = 12, hout = 70, rad = 400, soil[3] = {60, 58, 62};
        bool pump = false, valve = false, win = false, heat = false, shade = false;
    };
    static double r() { return QRandomGenerator::global()->generateDouble() - 0.5; }
    void tick() {
        for (G &g : m_g) {
            double target = g.fault == "helada" ? -2 : 12;
            g.tout += (target - g.tout) * 0.05 + r() * 0.2;
            g.rad = qBound(0.0, g.rad + r() * 40, 900.0);
            g.heat = g.tin < 8;  g.win = g.tin > 28;  g.shade = g.rad > 700;
            double eq = g.tout + (g.heat ? 10 : 0) + g.rad / 60 - (g.win ? 4 : 0);
            g.tin += (eq - g.tin) * 0.05 + r() * 0.1;
            g.hin = qBound(20.0, g.hin + r(), 95.0);  g.hout = qBound(20.0, g.hout + r(), 95.0);
            bool water = g.fault != "agua" && g.fault != "bomba";
            for (double &s : g.soil) s = qBound(0.0, s - 0.03 + (g.pump && g.valve ? 0.4 : 0.0), 100.0);
            g.pump = g.valve = water && (g.soil[0] + g.soil[1] + g.soil[2]) / 3 < 45;
        }
        emit changed();
    }
    QList<G> m_g;
    QTimer m_t;
};
