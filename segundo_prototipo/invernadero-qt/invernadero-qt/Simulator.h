#pragma once
#include <QObject>
#include <QTimer>
#include <QDateTime>
#include <QVariantList>
#include <QVariantMap>
#include <QRandomGenerator>

// Simulador de 3 invernaderos + motor de alarmas (prioridad, causa, acciones, reconocimiento, registro).
class Simulator : public QObject {
    Q_OBJECT
    Q_PROPERTY(QVariantList greenhouses READ greenhouses NOTIFY changed)
    Q_PROPERTY(QVariantList alarms READ alarms NOTIFY alarmsChanged)
    Q_PROPERTY(QVariantList logList READ logList NOTIFY alarmsChanged)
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
            m["crop"] = g.crop; m["fault"] = g.fault; m["name"] = QString("Invernadero %1").arg(i + 1);
            m["tin"] = g.fault == "sensor" ? QVariant() : QVariant(g.tin);
            m["hin"] = g.hin; m["tout"] = g.tout; m["hout"] = g.hout; m["rad"] = g.rad;
            m["soils"] = QVariantList{g.soil[0], g.soil[1], g.soil[2]};
            m["soil"] = (g.soil[0] + g.soil[1] + g.soil[2]) / 3;
            m["pump"] = g.pump; m["win"] = g.win; m["heat"] = g.heat; m["shade"] = g.shade;
            m["auto"] = g.automatic;
            QString lvl = "ok", msg = "Todo en orden"; int best = 0;
            for (const Alarm &a : m_a)
                if (a.gh == i && a.state != "resuelta" && rank(a.level) > best) { best = rank(a.level); lvl = a.level; msg = a.cause; }
            m["level"] = lvl; m["msg"] = msg;
            out << m;
        }
        return out;
    }
    QVariantList alarms() const {
        QVariantList out;
        for (const Alarm &a : m_a) {
            if (a.state == "resuelta") continue;
            QVariantMap m;
            m["id"] = a.id; m["gh"] = a.gh; m["ghName"] = QString("Invernadero %1").arg(a.gh + 1);
            m["level"] = a.level; m["levelName"] = levelName(a.level);
            m["cause"] = a.cause; m["sector"] = a.sector; m["when"] = a.when; m["state"] = a.state;
            m["stateName"] = a.state == "activa" ? "Sin atender" : "Atendida por el operador";
            QVariantList acts; for (const QString &s : a.actions) acts << s;
            m["actions"] = acts;
            out << m;
        }
        return out;
    }
    QVariantList logList() const {
        QVariantList out;
        for (const Log &l : m_log) out << QVariantMap{{"when", l.when}, {"gh", l.gh}, {"text", l.text}};
        return out;
    }
    Q_INVOKABLE QVariantList temps(int i) const {
        QVariantList o; for (double t : m_g[i].temps) o << t; return o;
    }
    Q_INVOKABLE QString color(const QString &l) const {
        return l == "crit" ? "#d32f2f" : l == "imp" ? "#ef6c00" : l == "aviso" ? "#f9a825" : "#2e7d32";
    }
    Q_INVOKABLE void setFault(int i, const QString &f) {
        m_g[i].fault = (f == "ninguno") ? "" : f; emit changed();
    }
    Q_INVOKABLE void setAuto(int i, bool on) { m_g[i].automatic = on; emit changed(); }
    Q_INVOKABLE void setDevice(int i, const QString &n, bool on) {
        G &g = m_g[i]; g.automatic = false;
        if (n == "pump") g.pump = on; else if (n == "win") g.win = on;
        else if (n == "heat") g.heat = on; else if (n == "shade") g.shade = on;
        emit changed();
    }
    // Reconocimiento del operador: queda registrado en el histórico.
    Q_INVOKABLE void acknowledge(int id) {
        for (Alarm &a : m_a)
            if (a.id == id && a.state == "activa") {
                a.state = "reconocida"; addLog(a.gh, "Reconocida por el operador: " + a.cause);
            }
        emit alarmsChanged();
    }
signals:
    void changed();
    void alarmsChanged();
private:
    struct G {
        QString crop, fault; QList<double> temps;
        double tin = 22, hin = 65, tout = 12, hout = 70, rad = 400, soil[3] = {60, 58, 62};
        bool pump = false, win = false, heat = false, shade = false, automatic = true;
    };
    struct Alarm { int id; int gh; QString code, level, cause, sector, when, state; QStringList actions; };
    struct Log { QString when; int gh; QString text; };
    static int rank(const QString &l) { return l == "crit" ? 3 : l == "imp" ? 2 : 1; }
    static QString levelName(const QString &l) { return l == "crit" ? "Crítica" : l == "imp" ? "Importante" : "Aviso"; }
    static QString now() { return QDateTime::currentDateTime().toString("dd/MM/yyyy HH:mm:ss"); }
    static double r() { return QRandomGenerator::global()->generateDouble() - 0.5; }
    void addLog(int gh, const QString &t) { m_log.prepend({now(), gh, t}); while (m_log.size() > 200) m_log.removeLast(); }
    void check(int i, const QString &code, bool on, const QString &lvl, const QString &cause,
               const QString &sector, const QStringList &acts) {
        for (Alarm &a : m_a)
            if (a.gh == i && a.code == code && a.state != "resuelta") {
                if (!on) { a.state = "resuelta"; addLog(i, "Resuelta: " + a.cause); emit alarmsChanged(); }
                return;
            }
        if (on) {
            m_a.append({++m_id, i, code, lvl, cause, sector, now(), "activa", acts});
            addLog(i, QString("Nueva alarma %1: %2").arg(levelName(lvl).toLower(), cause));
            emit alarmsChanged();
        }
    }
    void tick() {
        for (int i = 0; i < m_g.size(); ++i) {
            G &g = m_g[i];
            g.tout += ((g.fault == "helada" ? -2 : 12) - g.tout) * (g.fault == "helada" ? 0.25 : 0.05) + r() * 0.2;
            g.rad = qBound(0.0, g.rad + r() * 40, 900.0);
            if (g.automatic) { g.heat = g.tin < 8; g.win = g.tin > 28; g.shade = g.rad > 700; }
            g.tin += (g.tout + (g.heat ? 10 : 0) + g.rad / 60 - (g.win ? 4 : 0) - g.tin) * 0.05 + r() * 0.1;
            g.hin = qBound(20.0, g.hin + r(), 95.0); g.hout = qBound(20.0, g.hout + r(), 95.0);
            bool water = g.fault != "agua" && g.fault != "bomba";
            for (double &s : g.soil) s = qBound(0.0, s - 0.05 + (g.pump && water ? 0.4 : 0.0), 100.0);
            if (g.automatic) g.pump = water && (g.soil[0] + g.soil[1] + g.soil[2]) / 3 < 45;
            g.temps.append(g.tin); if (g.temps.size() > 120) g.temps.removeFirst();

            check(i, "helada", g.tout < 2, "crit",
                  QString("Temperatura exterior bajo 2 °C (%1 °C): alerta de helada").arg(g.tout, 0, 'f', 1),
                  "Todo el invernadero",
                  {"Comprobar que la calefacción está encendida", "Cerrar las ventanas cenitales",
                   "Revisar las zonas más expuestas del cultivo", "Avisar al técnico si baja de 0 °C"});
            check(i, "bomba", g.fault == "bomba", "imp", "La bomba de riego está averiada y no arranca",
                  "Riego – sectores 1, 2 y 3",
                  {"Revisar el térmico y el cuadro eléctrico de la bomba", "Regar a mano los sectores más secos", "Avisar al técnico"});
            check(i, "agua", g.fault == "agua", "imp", "Corte de agua: no llega agua a la red de riego",
                  "Entrada general de agua",
                  {"Comprobar la llave general y el depósito", "Preguntar si hay corte en la comunidad de regantes",
                   "Dejar el riego para cuando vuelva el agua"});
            check(i, "sensor", g.fault == "sensor", "aviso", "El sensor de temperatura interior no envía datos",
                  "Sector 1 – sonda de temperatura",
                  {"Revisar el cable y la alimentación del sensor", "Mientras tanto, vigilar con un termómetro",
                   "Avisar al técnico si no vuelve en 1 hora"});
        }
        emit changed();
    }
    QList<G> m_g; QList<Alarm> m_a; QList<Log> m_log; int m_id = 0; QTimer m_t;
};
