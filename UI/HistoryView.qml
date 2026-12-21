import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: histRoot
    implicitHeight: histCol.implicitHeight
    height: histCol.implicitHeight

    Connections {
        target: gcs
        function onHistoryDataUpdated() {
            thermalCanvas.requestPaint()
            topErrorsCanvas.requestPaint()
        }
    }

    ColumnLayout {
        id: histCol
        width: parent.width
        spacing: 10

        // Cabecera de Históricos
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            radius: 12
            color: "#FFFFFF"
            border.width: gcs.highContrast ? 2 : 1
            border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 8

                Column {
                    Layout.fillWidth: true
                    Text { text: rootWindow.tr("historyTitle"); color: "#0F172A"; font.pixelSize: 15; font.bold: true }
                }

                Rectangle {
                    height: 30; width: csvBtnTxt.implicitWidth + 20; radius: 9
                    color: "#047857"
                    Text { id: csvBtnTxt; anchors.centerIn: parent; text: rootWindow.tr("exportCsv"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.exportErrorsCSV() }
                }

                Rectangle {
                    height: 30; width: jsonBtnTxt.implicitWidth + 20; radius: 9
                    color: "#1E293B"
                    Text { id: jsonBtnTxt; anchors.centerIn: parent; text: rootWindow.tr("exportJson"); color: "#FFFFFF"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.exportErrorsJSON() }
                }

                Rectangle {
                    height: 30; width: backHistTxt.implicitWidth + 18; radius: 9
                    color: "#F1F5F9"
                    Text { id: backHistTxt; anchors.centerIn: parent; text: rootWindow.tr("backHome"); color: "#1E293B"; font.pixelSize: 11; font.bold: true }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: gcs.navigateTo("nexo") }
                }
            }
        }

        // 2 Gráficas vectoriales en paralelo
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            // Panel Izquierdo: Evolución Térmica de Invernaderos
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 50
                Layout.preferredHeight: 330
                radius: 12
                color: "#FFFFFF"
                border.width: gcs.highContrast ? 2 : 1
                border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: rootWindow.tr("thermalEvolution"); color: "#0F172A"; font.pixelSize: 14; font.bold: true; Layout.fillWidth: true }
                        Rectangle {
                            height: 20; width: last24hTxt.implicitWidth + 14; radius: 5; color: "#ECFDF5"; border.width: 1; border.color: "#A7F3D0"
                            Text { id: last24hTxt; anchors.centerIn: parent; text: rootWindow.tr("last24h"); color: "#065F46"; font.pixelSize: 10; font.bold: true }
                        }
                    }

                    // Leyenda
                    Row {
                        spacing: 14
                        Layout.alignment: Qt.AlignHCenter
                        Row { spacing: 4; Rectangle { width: 12; height: 4; color: "#047857"; anchors.verticalCenter: parent.verticalCenter } Text { text: rootWindow.tr("ghShort1") + " (" + (gcs.tempUnit === "F" ? "°F" : "°C") + ")"; font.pixelSize: 10; font.bold: true; color: "#334155" } }
                        Row { spacing: 4; Rectangle { width: 12; height: 4; color: "#0284C7"; anchors.verticalCenter: parent.verticalCenter } Text { text: rootWindow.tr("ghShort2") + " (" + (gcs.tempUnit === "F" ? "°F" : "°C") + ")"; font.pixelSize: 10; font.bold: true; color: "#334155" } }
                        Row { spacing: 4; Rectangle { width: 12; height: 4; color: "#D97706"; anchors.verticalCenter: parent.verticalCenter } Text { text: rootWindow.tr("ghShort3") + " (" + (gcs.tempUnit === "F" ? "°F" : "°C") + ")"; font.pixelSize: 10; font.bold: true; color: "#334155" } }
                    }

                    Canvas {
                        id: thermalCanvas
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            var series = gcs.historySeries
                            if (!series || series.length === 0) return

                            var padL = 38, padR = 14, padT = 12, padB = 26
                            var plotW = width - padL - padR
                            var plotH = height - padT - padB
                            if (plotW <= 10 || plotH <= 10) return

                            var minVal = 9999, maxVal = -9999
                            for (var i = 0; i < series.length; ++i) {
                                var vals = [
                                    gcs.convertTempValue(series[i].gh1),
                                    gcs.convertTempValue(series[i].gh2),
                                    gcs.convertTempValue(series[i].gh3)
                                ]
                                for (var k = 0; k < 3; ++k) {
                                    if (vals[k] < minVal) minVal = vals[k]
                                    if (vals[k] > maxVal) maxVal = vals[k]
                                }
                            }
                            minVal = Math.floor(minVal - 2)
                            maxVal = Math.ceil(maxVal + 2)
                            var span = Math.max(1, maxVal - minVal)

                            // Rejilla horizontal
                            ctx.strokeStyle = "#E2E8F0"
                            ctx.lineWidth = 1
                            ctx.fillStyle = "#64748B"
                            ctx.font = "bold 10px sans-serif"
                            ctx.textAlign = "right"
                            var steps = 4
                            for (var s = 0; s <= steps; ++s) {
                                var y = padT + (plotH * s / steps)
                                var vLbl = (maxVal - (span * s / steps)).toFixed(0)
                                ctx.beginPath()
                                ctx.moveTo(padL, y)
                                ctx.lineTo(padL + plotW, y)
                                ctx.stroke()
                                ctx.fillText(vLbl, padL - 6, y + 3)
                            }

                            // Etiquetas eje X
                            ctx.textAlign = "center"
                            var count = series.length
                            for (var j = 0; j < count; ++j) {
                                var x = padL + (count > 1 ? (plotW * j / (count - 1)) : plotW / 2)
                                ctx.fillText(series[j].label, x, padT + plotH + 16)
                            }

                            function drawLine(propName, strokeCol) {
                                ctx.strokeStyle = strokeCol
                                ctx.lineWidth = 2.5
                                ctx.beginPath()
                                for (var idx = 0; idx < count; ++idx) {
                                    var val = gcs.convertTempValue(series[idx][propName])
                                    var px = padL + (count > 1 ? (plotW * idx / (count - 1)) : plotW / 2)
                                    var py = padT + plotH - ((val - minVal) / span) * plotH
                                    if (idx === 0) ctx.moveTo(px, py)
                                    else ctx.lineTo(px, py)
                                }
                                ctx.stroke()

                                ctx.fillStyle = strokeCol
                                for (var idx2 = 0; idx2 < count; ++idx2) {
                                    var val2 = gcs.convertTempValue(series[idx2][propName])
                                    var px2 = padL + (count > 1 ? (plotW * idx2 / (count - 1)) : plotW / 2)
                                    var py2 = padT + plotH - ((val2 - minVal) / span) * plotH
                                    ctx.beginPath()
                                    ctx.arc(px2, py2, 3, 0, Math.PI * 2)
                                    ctx.fill()
                                }
                            }

                            drawLine("gh1", "#047857")
                            drawLine("gh2", "#0284C7")
                            drawLine("gh3", "#D97706")
                        }
                    }
                }
            }

            // Panel Derecho: Top 5 Errores Más Frecuentes
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 50
                Layout.preferredHeight: 330
                radius: 12
                color: "#FFFFFF"
                border.width: gcs.highContrast ? 2 : 1
                border.color: gcs.highContrast ? "#0F172A" : "#E2E8F0"

                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        Column {
                            Layout.fillWidth: true
                            Text { text: rootWindow.tr("top5ErrorsTitle"); color: "#0F172A"; font.pixelSize: 14; font.bold: true }
                            Text { text: rootWindow.tr("top5ErrorsSub"); color: "#64748B"; font.pixelSize: 10 }
                        }
                        Rectangle {
                            height: 22; width: totErrTxt.implicitWidth + 14; radius: 6
                            color: "#FEF2F2"; border.width: 1; border.color: "#FECACA"
                            Text { id: totErrTxt; anchors.centerIn: parent; text: rootWindow.tr("totalFaults").replace("%1", gcs.totalTop5ErrorsCount()); color: "#991B1B"; font.pixelSize: 10; font.bold: true }
                        }
                    }

                    Canvas {
                        id: topErrorsCanvas
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)

                            var list = gcs.top5Errors()
                            if (!list || list.length === 0) return

                            var padL = 175, padR = 28, padT = 8, padB = 22
                            var plotW = width - padL - padR
                            var plotH = height - padT - padB
                            if (plotW <= 10 || plotH <= 10) return

                            var maxCount = 1
                            for (var i = 0; i < list.length; ++i) {
                                if (list[i].count > maxCount) maxCount = list[i].count
                            }
                            maxCount = Math.ceil(maxCount * 1.15)

                            var colors = ["#DC2626", "#EA580C", "#D97706", "#0284C7", "#475569"]
                            var rowH = plotH / list.length

                            // Líneas verticales
                            ctx.strokeStyle = "#E2E8F0"
                            ctx.lineWidth = 1
                            ctx.fillStyle = "#64748B"
                            ctx.font = "bold 10px sans-serif"
                            ctx.textAlign = "center"
                            for (var g = 0; g <= 4; ++g) {
                                var gx = padL + (plotW * g / 4)
                                ctx.beginPath()
                                ctx.moveTo(gx, padT)
                                ctx.lineTo(gx, padT + plotH)
                                ctx.stroke()
                                ctx.fillText(Math.round(maxCount * g / 4), gx, padT + plotH + 14)
                            }

                            for (var idx = 0; idx < list.length; ++idx) {
                                var item = list[idx]
                                var yCenter = padT + rowH * idx + rowH / 2
                                var barH = Math.min(20, rowH * 0.58)
                                var barW = (item.count / maxCount) * plotW

                                // Etiqueta izquierda
                                ctx.fillStyle = "#0F172A"
                                ctx.font = "bold 10px sans-serif"
                                ctx.textAlign = "right"
                                ctx.fillText(item.code + " · " + item.label, padL - 8, yCenter + 3)

                                // Barra horizontal
                                ctx.fillStyle = colors[idx % colors.length]
                                ctx.fillRect(padL, yCenter - barH / 2, barW, barH)

                                // Valor numérico
                                ctx.fillStyle = "#0F172A"
                                ctx.textAlign = "left"
                                ctx.fillText(item.count, padL + barW + 6, yCenter + 3)
                            }
                        }
                    }

                    // Chips resumen Top 5
                    Row {
                        spacing: 6
                        Repeater {
                            model: gcs.top5Errors()
                            delegate: Rectangle {
                                height: 20; width: chipRow.width + 12; radius: 5
                                color: "#F1F5F9"
                                Row {
                                    id: chipRow; anchors.centerIn: parent; spacing: 3
                                    Text { text: "#" + (index + 1); font.pixelSize: 9; font.bold: true; color: "#334155" }
                                    Text { text: modelData.code; font.pixelSize: 9; font.bold: true; color: "#B91C1C"; font.family: "Consolas" }
                                    Text { text: ": " + modelData.count; font.pixelSize: 9; font.bold: true; color: "#0F172A" }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}