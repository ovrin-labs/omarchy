pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as C
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui as UI

UI.Panel {
    id: root
    moduleName: "ovrin.plugin-manager"
    ipcTarget: "ovrin.plugin-manager"
    implicitWidth: Style.bar.iconSlot
    implicitHeight: bar ? bar.barSize : Style.space(26)
    property string query: ""
    property string category: "all"
    property string selectedId: ""
    readonly property var selected: backend.plugins.find(p => p.id === selectedId) || null
    readonly property var filtered: backend.plugins.filter(function(p) {
        let categoryMatch = root.category === "all"
            || (root.category === "enabled" && p.enabled)
            || (root.category === "disabled" && !p.enabled)
            || (root.category === "bar" && p.kinds.indexOf("bar-widget") >= 0)
            || (root.category === "user" && !p.firstParty)
        return categoryMatch && [p.name, p.id, p.description].join(" ").toLowerCase().includes(root.query.toLowerCase())
    })
    readonly property int enabledCount: backend.plugins.filter(p => p.enabled).length
    readonly property color secondary: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.7)
    function change(action, plugin) {
        if (!plugin || plugin.protected) return
        backend.request({action: action, id: plugin.id})
    }
    function move(section, index) {
        if (!selected || selected.protected) return
        let request = {action: "move", id: selected.id, section: section}
        if (index !== undefined) request.index = index
        backend.request(request)
    }

    Backend { id: backend; panelOpen: root.opened }

    IpcHandler {
        target: "ovrin.plugin-manager-status"
        function status(): string {
            return JSON.stringify({
                opened: root.opened,
                busy: backend.busy,
                requests: backend.requestCount,
                plugins: backend.plugins.length,
                error: backend.error
            })
        }
    }

    UI.BarIconButton {
        id: launcher
        anchors.fill: parent
        bar: root.bar
        foreground: root.barForeground
        tooltipText: "OVRIN Plugin Manager"
        onPressed: root.toggle()
        iconComponent: Item {
            Repeater {
                model: 3
                delegate: Item {
                    required property int index
                    x: parent.width * 0.16
                    y: parent.height * (0.2 + index * 0.3)
                    width: parent.width * 0.68
                    height: 2
                    Rectangle { anchors.fill: parent; color: root.barForeground; radius: 1 }
                    Rectangle {
                        x: parent.width * (parent.index === 1 ? 0.65 : 0.25) - width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: 4; height: 6; radius: 1
                        color: Commons.Color.background
                        border.color: root.barForeground
                        border.width: 1
                    }
                }
            }
        }
    }

    PanelWindow {
        id: window
        visible: root.opened
        screen: launcher.QsWindow.window ? launcher.QsWindow.window.screen : null
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "ovrin-plugin-manager"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        onVisibleChanged: if (visible) Qt.callLater(function() { search.forceActiveFocus() })
        Rectangle { anchors.fill: parent; color: Commons.Color.menu.scrim }
        MouseArea { anchors.fill: parent; onClicked: root.close() }
        Rectangle {
            id: card
            anchors.centerIn: parent
            width: Math.min(parent.width - 40, Style.space(1080))
            height: Math.min(parent.height - 64, Style.space(730))
            color: Commons.Color.background
            radius: Style.cornerRadius
            border.width: 1
            border.color: Commons.Color.popups.border
            MouseArea { anchors.fill: parent }
            Keys.onEscapePressed: root.close()
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Style.space(24)
                spacing: Style.space(16)
                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        Text { text: "Plugin Manager"; color: Commons.Color.foreground; font.family: Style.font.family; font.pixelSize: Style.space(26); font.bold: true }
                        Text { text: backend.plugins.length + " installed  ·  " + root.enabledCount + " enabled"; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.body }
                    }
                    Item { Layout.fillWidth: true }
                    UI.Button { text: backend.busy ? "Working…" : "Refresh"; bordered: true; focusable: true; enabled: !backend.busy; onClicked: backend.request({action: "list"}) }
                    UI.Button { text: "Close"; bordered: true; focusable: true; onClicked: root.close() }
                }
                UI.TextField {
                    id: search
                    Layout.fillWidth: true
                    placeholderText: "Search installed plugins…"
                    onTextChanged: root.query = text
                    Keys.onEscapePressed: root.close()
                    Accessible.name: "Search installed plugins"
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Style.space(6)
                    Repeater {
                        model: [{key:"all", name:"All installed"}, {key:"user", name:"Added by you"}, {key:"bar", name:"Bar widgets"}, {key:"enabled", name:"Enabled"}, {key:"disabled", name:"Disabled"}]
                        delegate: UI.Button {
                            required property var modelData
                            text: modelData.name; selected: root.category === modelData.key
                            bordered: true; focusable: true
                            onClicked: root.category = modelData.key
                        }
                    }
                    Item { Layout.fillWidth: true }
                }
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Style.space(20)
                    C.ScrollView {
                        id: scroll
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        contentWidth: availableWidth
                        C.ScrollBar.horizontal.policy: C.ScrollBar.AlwaysOff
                        Column {
                            width: scroll.availableWidth
                            spacing: Style.space(6)
                            Repeater {
                                model: root.filtered
                                delegate: Rectangle {
                                    id: row
                                    required property var modelData
                                    width: parent.width
                                    height: Style.space(74)
                                    radius: Style.cornerRadius
                                    color: root.selectedId === modelData.id ? Commons.Color.menu.selectedBackground : "transparent"
                                    border.width: 1
                                    border.color: root.selectedId === modelData.id ? Commons.Color.accent : Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.14)
                                    MouseArea { anchors.fill: parent; onClicked: root.selectedId = row.modelData.id }
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: Style.space(12)
                                        spacing: Style.space(12)
                                        Rectangle { implicitWidth: 7; implicitHeight: 7; radius: 4; color: row.modelData.enabled ? Commons.Color.accent : Commons.Color.muted }
                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: Style.space(3)
                                            Text { Layout.fillWidth: true; text: row.modelData.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: Commons.Color.foreground; font.family: Style.font.family; font.pixelSize: Style.font.body; font.bold: true }
                                            Text { Layout.fillWidth: true; text: (row.modelData.firstParty ? "Built-in" : "User plugin") + (row.modelData.section ? "  ·  " + row.modelData.section + " bar" : "") ; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.bodySmall; elide: Text.ElideRight }
                                        }
                                        UI.Button {
                                            text: row.modelData.protected ? "Protected" : row.modelData.enabled ? "Disable" : "Enable"
                                            enabled: !backend.busy && !row.modelData.protected
                                            opacity: enabled ? 1 : 0.5
                                            bordered: true; focusable: true
                                            onClicked: { root.selectedId = row.modelData.id; root.change(row.modelData.enabled ? "disable" : "enable", row.modelData) }
                                        }
                                    }
                                }
                            }
                            Text { visible: root.filtered.length === 0; width: parent.width; text: backend.busy ? "Loading installed plugins…" : "No plugins match your search."; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.body; wrapMode: Text.WordWrap }
                        }
                    }
                    Rectangle { Layout.fillHeight: true; implicitWidth: 1; color: Qt.rgba(Commons.Color.foreground.r, Commons.Color.foreground.g, Commons.Color.foreground.b, 0.16) }
                    C.ScrollView {
                        id: detailsScroll
                        Layout.preferredWidth: Style.space(340)
                        Layout.fillHeight: true
                        clip: true
                        contentWidth: availableWidth
                        C.ScrollBar.horizontal.policy: C.ScrollBar.AlwaysOff
                        ColumnLayout {
                            width: detailsScroll.availableWidth
                            spacing: Style.space(16)
                            Text { Layout.fillWidth: true; text: root.selected ? root.selected.name : "Your plugins, in one place"; textFormat: Text.PlainText; wrapMode: Text.WordWrap; color: Commons.Color.foreground; font.family: Style.font.family; font.pixelSize: Style.space(21); font.bold: true }
                            Text { Layout.fillWidth: true; text: root.selected ? root.selected.description || "No description provided." : "Select a plugin to see its details and control where it appears on the bar."; textFormat: Text.PlainText; wrapMode: Text.WordWrap; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.body }
                            Text { Layout.fillWidth: true; visible: !!root.selected; text: root.selected ? (root.selected.enabled ? "Enabled" : "Disabled") + "  ·  " + (root.selected.firstParty ? "Built-in" : "User plugin") : ""; color: Commons.Color.accent; font.family: Style.font.family; font.pixelSize: Style.font.body }
                            Text { Layout.fillWidth: true; visible: !!root.selected; text: root.selected ? root.selected.kinds.join(" · ") : ""; wrapMode: Text.WordWrap; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.bodySmall }
                            ColumnLayout {
                                Layout.fillWidth: true
                                visible: !!root.selected && root.selected.enabled && root.selected.kinds.indexOf("bar-widget") >= 0 && !root.selected.protected
                                Text { text: "BAR PLACEMENT"; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.caption; font.bold: true }
                                Flow {
                                    Layout.fillWidth: true
                                    spacing: Style.space(6)
                                    Repeater {
                                        model: [
                                            { key: "left", label: "Left" },
                                            { key: "centerBegin", label: "Center L" },
                                            { key: "center", label: "Center" },
                                            { key: "centerEnd", label: "Center R" },
                                            { key: "right", label: "Right" }
                                        ]
                                        delegate: UI.Button {
                                            required property var modelData
                                            text: modelData.label
                                            selected: !!root.selected && root.selected.section === modelData.key
                                            enabled: !backend.busy; bordered: true; focusable: true
                                            onClicked: root.move(modelData.key)
                                        }
                                    }
                                }
                                RowLayout {
                                    UI.Button { text: "← Earlier"; bordered: true; focusable: true; enabled: !backend.busy && !!root.selected && root.selected.position > 0; onClicked: root.move(root.selected.section, root.selected.position - 1) }
                                    UI.Button { text: "Later →"; bordered: true; focusable: true; enabled: !backend.busy && !!root.selected && root.selected.position >= 0 && root.selected.position < root.selected.sectionSize - 1; onClicked: root.move(root.selected.section, root.selected.position + 1) }
                                }
                            }
                            Text { Layout.fillWidth: true; visible: !!root.selected && root.selected.protected; text: "Kept available so you can always access the bar and its manager."; wrapMode: Text.WordWrap; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.bodySmall }
                            Text { Layout.fillWidth: true; text: root.selected ? root.selected.id : ""; textFormat: Text.PlainText; wrapMode: Text.WrapAnywhere; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.bodySmall }
                            Text { Layout.fillWidth: true; text: root.selected ? root.selected.sourceDir : ""; textFormat: Text.PlainText; wrapMode: Text.WrapAnywhere; color: root.secondary; font.family: Style.font.family; font.pixelSize: Style.font.bodySmall }
                        }
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: backend.error || backend.message || "Changes apply immediately. Disabled plugins stay installed."
                    textFormat: Text.PlainText
                    color: backend.error ? Commons.Color.urgent : root.secondary
                    wrapMode: Text.WordWrap
                    font.family: Style.font.family
                    font.pixelSize: Style.font.bodySmall
                }
            }
        }
    }
}
