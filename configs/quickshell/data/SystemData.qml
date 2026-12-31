pragma Singleton
import QtQuick
import Quickshell.Io

// Central system-stats provider. Any file can `import "../data"` and read
// SystemData.cpuOverall, SystemData.ramParts, SystemData.uploadHist, etc.
// Widgets bind directly to these properties, so graphs repaint themselves
// via onXChanged handlers instead of SystemData reaching into the UI.
Item {
    id: root

    // --------------------------------------------------------------
    // CPU
    // --------------------------------------------------------------
    property real cpuOverall: 0
    property string cpuText: "0%"
    property var coreUsages: []
    property var prevCpu: []

    // --------------------------------------------------------------
    // RAM
    // --------------------------------------------------------------
    property string ramText: "0.0 GB"
    property real ramPct: 0
    property var ramParts: []

    // --------------------------------------------------------------
    // NETWORK
    // --------------------------------------------------------------
    property string txRate: "0 B/s"
    property string rxRate: "0 B/s"
    property var uploadHist: []
    property var downloadHist: []
    property real prevRx: 0
    property real prevTx: 0
    property real prevNetTime: 0
    property string cachedTxRate: ""
    property string cachedRxRate: ""

    // ================================================================
    // PROC FILES
    // ================================================================
    FileView {
        id: cpuFile
        path: "/proc/stat"
        preload: true
        blockLoading: true
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        preload: true
        blockLoading: true
    }

    FileView {
        id: netFile
        path: "/proc/net/dev"
        preload: true
        blockLoading: true
    }

    Component.onCompleted: {
        uploadHist = new Array(15).fill(0)
        downloadHist = new Array(15).fill(0)

        sampleCpu()
        sampleRam()
        sampleNetwork()
    }

    // ================================================================
    // HISTORY BUFFER
    // ================================================================
    function updateHistory(hist, val) {
        var newHist = hist.slice(1)
        newHist.push(val)
        return newHist
    }

    // ================================================================
    // CPU
    // ================================================================
    function sampleCpu() {
        cpuFile.reload()
        cpuFile.waitForJob() // reload() alone leaves text() returning stale data
        var content = cpuFile.text()
        if (!content) return

        var lines = content.split("\n")
        var current = []

        // Dynamic - no artificial core-count cap, works on any core count.
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i]
            if (!/^cpu[0-9]*\s/.test(line)) continue

            var parts = line.trim().split(/\s+/)
            if (parts.length < 5) continue

            var total = 0
            var idle = 0

            for (var j = 1; j < Math.min(parts.length, 8); j++) {
                var val = Number(parts[j]) || 0
                total += val
                if (j === 4 || j === 5) idle += val
            }

            current.push({
                name: parts[0],
                total: total,
                idle: idle
            })
        }

        if (prevCpu.length === 0) {
            prevCpu = current
            return
        }

        var cores = []
        var overall = 0
        var minCores = Math.min(current.length, prevCpu.length)

        for (var k = 0; k < minCores; k++) {
            var now = current[k]
            var old = prevCpu[k]

            if (!now || !old) continue

            var totalDelta = now.total - old.total
            var idleDelta = now.idle - old.idle

            var usage = totalDelta > 0 ? ((totalDelta - idleDelta) / totalDelta) * 100 : 0
            usage = Math.max(0, Math.min(100, usage))

            if (now.name === "cpu") {
                overall = usage
            } else {
                var coreNum = Number(now.name.replace("cpu", ""))
                cores.push({
                    name: "Core " + coreNum,
                    value: usage,
                    text: usage.toFixed(1) + "%"
                })
            }
        }

        prevCpu = current
        cpuOverall = overall
        cpuText = overall.toFixed(0) + "%"
        coreUsages = cores
    }

    // ================================================================
    // RAM
    // ================================================================
    function sampleRam() {
        memFile.reload()
        memFile.waitForJob()
        var content = memFile.text()
        if (!content) return

        var lines = content.split("\n")

        var memTotal = 0, memAvailable = 0
        var buffers = 0, cached = 0, sreclaimable = 0
        var activeAnon = 0, inactiveAnon = 0, shmem = 0
        var swapTotal = 0, swapFree = 0

        for (var i = 0; i < lines.length; i++) {
            var parts = lines[i].trim().split(/\s+/)
            if (parts.length < 2) continue

            var key = parts[0]
            var val = Number(parts[1]) || 0

            switch (key) {
                case "MemTotal:": memTotal = val; break
                case "MemAvailable:": memAvailable = val; break
                case "Buffers:": buffers = val; break
                case "Cached:": cached = val; break
                case "SReclaimable:": sreclaimable = val; break
                case "Active(anon):": activeAnon = val; break
                case "Inactive(anon):": inactiveAnon = val; break
                case "Shmem:": shmem = val; break
                case "SwapTotal:": swapTotal = val; break
                case "SwapFree:": swapFree = val; break
            }
        }

        if (memTotal <= 0) return

        var used = Math.max(0, memTotal - memAvailable)
        var appMem = Math.min(activeAnon + inactiveAnon + shmem, used)
        var cacheMem = Math.min(cached + buffers + sreclaimable, Math.max(0, used - appMem))
        var otherMem = Math.max(0, used - appMem - cacheMem)
        var swapUsed = swapTotal > 0 ? Math.max(0, swapTotal - swapFree) : 0

        ramParts = [
            {
                label: "App",
                color: "#ffffff",
                textColor: "#ffffff",
                value: appMem / memTotal,
                text: (appMem / 1024 / 1024).toFixed(1) + " GB"
            },
            {
                label: "Cached",
                color: "#777777",
                textColor: "#dddddd",
                value: cacheMem / memTotal,
                text: (cacheMem / 1024 / 1024).toFixed(1) + " GB"
            },
            {
                label: "Other",
                color: "#444444",
                textColor: "#aaaaaa",
                value: otherMem / memTotal,
                text: (otherMem / 1024 / 1024).toFixed(1) + " GB"
            },
            {
                label: "Swap",
                color: "#333333",
                textColor: "#888888",
                value: swapUsed / memTotal,
                text: (swapUsed / 1024 / 1024).toFixed(1) + " GB"
            }
        ]

        ramPct = Math.max(0, Math.min(1, used / memTotal))
        ramText = (used / 1024 / 1024).toFixed(1) + " GB"
    }

    // ================================================================
    // NETWORK
    // ================================================================
    function formatSpeed(val) {
        if (val >= 1048576)
            return (val / 1048576).toFixed(1) + " MB/s"
        if (val >= 1024)
            return (val / 1024).toFixed(0) + " KB/s"
        return val.toFixed(0) + " B/s"
    }

    function sampleNetwork() {
        netFile.reload()
        netFile.waitForJob()
        var content = netFile.text()
        if (!content) return

        var lines = content.split("\n")
        var rx = 0, tx = 0

        for (var i = 2; i < lines.length; i++) {
            var line = lines[i].trim()
            if (!line) continue

            var parts = line.split(/\s+/)
            if (parts.length < 10) continue

            var iface = parts[0].replace(":", "")
            if (iface === "lo") continue

            rx += Number(parts[1]) || 0
            tx += Number(parts[9]) || 0
        }

        var now = Date.now()

        if (prevRx > 0 && prevNetTime > 0) {
            var elapsed = (now - prevNetTime) / 1000

            if (elapsed > 0) {
                var rxSpeed = Math.max(0, (rx - prevRx) / elapsed)
                var txSpeed = Math.max(0, (tx - prevTx) / elapsed)

                var newRx = formatSpeed(rxSpeed)
                var newTx = formatSpeed(txSpeed)

                if (newRx !== cachedRxRate || newTx !== cachedTxRate) {
                    cachedRxRate = newRx
                    cachedTxRate = newTx
                    rxRate = newRx
                    txRate = newTx
                }

                downloadHist = updateHistory(downloadHist, rxSpeed)
                uploadHist = updateHistory(uploadHist, txSpeed)
            }
        }

        prevRx = rx
        prevTx = tx
        prevNetTime = now
    }

    // ================================================================
    // INDEPENDENT SAMPLING TIMERS
    // ================================================================

    // CPU: responsive updates
    Timer {
        interval: 1200
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sampleCpu()
    }

    // Network: throughput monitoring
    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sampleNetwork()
    }

    // RAM: slower-changing statistics
    Timer {
        interval: 2500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.sampleRam()
    }
}
