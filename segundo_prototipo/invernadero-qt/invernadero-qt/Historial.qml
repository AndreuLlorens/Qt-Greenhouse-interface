import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
Page {
    property int gi
    title: "Historial y gráficas – Invernadero " + (gi + 1)
    Connections { target: sim; function onChanged() { cv.requestPaint() } }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 8
        Label { id: rng; font.pixelSize: 18 }
        Canvas {
            id: cv; Layout.fillWidth: true; Layout.preferredHeight: 200
            onPaint: {
                var c = getContext("2d"); c.reset();
                var t = sim.temps(gi); if (t.length < 2) return;
                var lo = Math.min.apply(null, t), hi = Math.max.apply(null, t);
                var mn = lo - 1, mx = hi + 1;
                c.strokeStyle = "#2e7d32"; c.lineWidth = 2; c.beginPath();
                for (var i = 0; i < t.length; i++) {
                    var x = i * width / (t.length - 1), y = height - (t[i] - mn) / (mx - mn) * height;
                    if (i) c.lineTo(x, y); else c.moveTo(x, y);
                }
                c.stroke();
                rng.text = "Temperatura dentro (últimos " + t.length + " s): mínima " + lo.toFixed(1) + " °C · máxima " + hi.toFixed(1) + " °C";
            }
        }
        Label { text: "Registro de avisos y acciones"; font.bold: true }
        ListView {
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            model: sim.logList.filter(e => e.gh === gi)
            delegate: Label { width: ListView.view.width; wrapMode: Text.Wrap; text: modelData.when + " — " + modelData.text }
        }
    }
}
