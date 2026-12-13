import QtQuick
import Quickshell.Io

Item {
    id: root
    property string helperPath: decodeURIComponent(Qt.resolvedUrl("backend.py").toString().replace(/^file:\/\//, ""))
    property var plugins: []
    property string error: ""
    property string message: ""
    property string busyId: ""
    property int requestCount: 0
    property bool panelOpen: false
    property bool busy: false

    // Only user events start work. Process completion never starts another process.
    onPanelOpenChanged: if (panelOpen) request({action: "list"})

    function request(payload) {
        if (busy) return false
        error = ""
        message = ""
        busyId = payload.id || ""
        busy = true
        requestCount++
        worker.command = ["python3", helperPath, JSON.stringify(payload)]
        worker.running = true
        return true
    }

    Process {
        id: worker
        stdout: StdioCollector { id: output }
        stderr: StdioCollector { id: errors }
        onExited: function(code) {
            root.busy = false
            root.busyId = ""
            try {
                let reply = JSON.parse(output.text)
                if (code !== 0 || reply.error) throw new Error(reply.error || errors.text || "Request failed")
                if (!Array.isArray(reply.plugins)) throw new Error("Invalid plugin list")
                root.plugins = reply.plugins
                root.message = reply.message || ""
            } catch (e) {
                root.error = String(e.message || e)
            }
        }
    }
}
