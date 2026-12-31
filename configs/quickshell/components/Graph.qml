import QtQuick

// One Canvas, three drawing modes - replaces the three separate
// hand-written canvases (cpuGraph / ramRing / net*Graph) from the
// original monolithic file.
//
//   mode: "bars"     -> values: [{ value: 0-100 }, ...]      (CPU cores)
//   mode: "ring"      -> ringParts: [{ value: 0-1, color }]   (RAM breakdown)
//   mode: "waveform"  -> values: [number, ...]                (network history)
//
// Repaints happen automatically whenever the bound data changes -
// no manual `dirty` flags or requestPaint() calls needed from callers.
Canvas {
    id: graph

    property string mode: "waveform"
    property var values: []
    property var ringParts: []
    property real ringRadius: 45
    property real ringLineWidth: 13

    // Waveform mode: EMA-smoothed scale so a single spike doesn't
    // yank the whole graph's y-axis around between frames.
    property real waveformSmoothing: 0.85
    property real smoothedMax: 0

    onValuesChanged: requestPaint()
    onRingPartsChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)

        if (mode === "waveform") paintWaveform(ctx)
        else if (mode === "bars") paintBars(ctx)
        else if (mode === "ring") paintRing(ctx)
    }

    function paintWaveform(ctx) {
        var w = width, h = height
        var hist = values
        if (!hist || hist.length < 2) return

        var currentMax = 1024
        for (var i = 0; i < hist.length; i++)
            if (hist[i] > currentMax) currentMax = hist[i]

        smoothedMax = smoothedMax > 0
            ? smoothedMax * waveformSmoothing + currentMax * (1 - waveformSmoothing)
            : currentMax

        var maxVal = smoothedMax
        if (maxVal <= 0) return

        // Filled area
        ctx.beginPath()
        ctx.moveTo(0, h)
        for (var j = 0; j < hist.length; j++) {
            var x = j * w / (hist.length - 1)
            var y = h - (hist[j] / maxVal) * (h - 3)
            ctx.lineTo(x, y)
        }
        ctx.lineTo(w, h)
        ctx.closePath()
        ctx.fillStyle = "rgba(255,255,255,0.18)"
        ctx.fill()

        // Line
        ctx.beginPath()
        for (var k = 0; k < hist.length; k++) {
            var px = k * w / (hist.length - 1)
            var py = h - (hist[k] / maxVal) * (h - 3)
            if (k === 0) ctx.moveTo(px, py)
            else ctx.lineTo(px, py)
        }
        ctx.lineWidth = 1.4
        ctx.strokeStyle = "#ffffff"
        ctx.stroke()
    }

    function paintBars(ctx) {
        var cores = values
        if (!cores || cores.length === 0) return

        var count = cores.length
        var gap = 4
        var bw = (width - gap * (count - 1)) / count

        for (var i = 0; i < count; i++) {
            var bh = Math.max(2, cores[i].value / 100 * height)
            var x = i * (bw + gap)
            var y = height - bh

            ctx.fillStyle = "#dddddd"
            ctx.fillRect(x, y, bw, bh)
            ctx.fillStyle = "#ffffff"
            ctx.fillRect(x, y, bw, Math.min(3, bh))
        }
    }

    function paintRing(ctx) {
        var cx = width / 2
        var cy = height / 2
        var r = ringRadius
        var lw = ringLineWidth

        ctx.beginPath()
        ctx.arc(cx, cy, r, 0, Math.PI * 2)
        ctx.lineWidth = lw
        ctx.strokeStyle = "#222222"
        ctx.stroke()

        var start = -Math.PI / 2
        var parts = (ringParts || []).slice(0, 3)

        for (var i = 0; i < parts.length; i++) {
            if (parts[i].value <= 0) continue
            var angle = Math.PI * 2 * parts[i].value
            ctx.beginPath()
            ctx.arc(cx, cy, r, start, start + angle)
            ctx.lineWidth = lw
            ctx.strokeStyle = parts[i].color
            ctx.stroke()
            start += angle
        }
    }

    Component.onCompleted: requestPaint()
}
