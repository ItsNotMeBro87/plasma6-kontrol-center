import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

// KDE Connect devices, used by the page and by the banner: flat rows on the panel background,
// an arrow opens a menu of actions, and files can be dropped on a row.
Column {
    id: l
    property var ctl
    property color ink: "white"
    property int limit: 99
    property string openId: ""
    readonly property int textType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering
    spacing: 2

    function tint(a) { return Qt.rgba(ink.r, ink.g, ink.b, a) }
    function typeIcon(t) {
        return ctl.iconBase + (t === "laptop" ? "device-laptop.svg" : t === "desktop" ? "device-desktop.svg"
               : t === "tablet" ? "device-tablet.svg" : t === "tv" ? "device-tv.svg" : "device-mobile.svg")
    }
    // the same system (Breeze) icons KDE uses
    function batteryIcon(p, charging) {
        var n = String(Math.round(p / 10) * 10)
        while (n.length < 3) n = "0" + n
        return "battery-" + n + (charging ? "-charging" : "")
    }
    function signalIcon(s) { return s < 0 ? "network-mobile-off" : "network-mobile-" + [0, 20, 60, 80, 100][Math.min(4, s)] }

    Repeater {
        model: l.ctl.kcDevices.slice(0, l.limit)
        delegate: Rectangle {
            id: row
            required property var modelData
            readonly property var d: modelData
            readonly property bool open: l.openId === d.id
            width: l.width
            height: body.implicitHeight + 8
            radius: Math.min(l.ctl.theme.kcRadius, height / 2)
            color: drop.containsDrag ? l.tint(0.22) : (open || hover.hovered ? l.tint(0.08) : "transparent")
            border.width: drop.containsDrag ? 1 : 0
            border.color: l.tint(0.6)
            HoverHandler { id: hover }

            DropArea {
                id: drop
                anchors.fill: parent
                keys: ["text/uri-list"]
                enabled: row.d.plugins.indexOf("share") >= 0
                onDropped: function(e) { l.ctl.kcSend(row.d.id, e.urls); e.accept() }
            }
            Column {
                id: body
                x: 8; y: 4
                width: parent.width - 16
                spacing: 2
                Item {
                    width: parent.width
                    height: 36
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: l.openId = row.open ? "" : row.d.id }
                    RowLayout {
                        anchors.fill: parent
                        spacing: 6
                        SharpIcon { Layout.preferredWidth: 22; Layout.preferredHeight: 22; source: l.typeIcon(row.d.type); isMask: true; color: l.ink }
                        Text { renderType: l.textType; Layout.fillWidth: true; Layout.leftMargin: 4; text: row.d.name; textFormat: Text.PlainText; elide: Text.ElideRight; color: l.ink; font.pixelSize: 14; font.bold: true }
                        SharpIcon {   // shown for devices that have a mobile network plugin; crossed out without signal
                            visible: row.d.type === "phone" || row.d.signal >= 0
                            Layout.preferredWidth: 18; Layout.preferredHeight: 18
                            source: l.signalIcon(row.d.signal); isMask: true; color: l.ink
                        }
                        SharpIcon {
                            visible: row.d.battery >= 0
                            Layout.preferredWidth: 18; Layout.preferredHeight: 18
                            source: l.batteryIcon(row.d.battery, row.d.charging); isMask: true; color: l.ink
                        }
                        Text { renderType: l.textType; visible: row.d.battery >= 0; text: row.d.battery + "%"; color: l.ink; font.pixelSize: 13 }
                        SharpIcon {
                            Layout.preferredWidth: 18; Layout.preferredHeight: 18; Layout.leftMargin: 4
                            source: l.ctl.iconBase + (row.open ? "chevron-up.svg" : "chevron-down.svg"); isMask: true; color: l.ink
                        }
                    }
                }
                Rectangle { visible: row.open; width: parent.width; height: 1; color: l.tint(0.18) }
                Repeater {
                    model: row.open ? [ { a: "pick", k: "kc_share", p: "share", i: "document-share" },
                                        { a: "folder", k: "kc_folder", p: "share", i: "folder" },
                                        { a: "ring", k: "kc_ring", p: "findmyphone", i: "audio-volume-high" },
                                        { a: "browse", k: "kc_browse", p: "sftp", i: "document-open-folder" },
                                        { a: "sms", k: "kc_sms", p: "sms", i: "mail-message" },
                                        { a: "settings", k: "kc_settings", p: "", i: "configure" } ]
                                      .filter(function(x) { return x.p === "" || row.d.plugins.indexOf(x.p) >= 0 }) : []
                    delegate: Rectangle {
                        id: item
                        required property var modelData
                        width: body.width
                        height: 32
                        radius: Math.min(l.ctl.theme.kcRadius, height / 2)
                        color: hit.containsMouse ? l.tint(0.14) : "transparent"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 30
                            spacing: 10
                            SharpIcon { Layout.preferredWidth: 16; Layout.preferredHeight: 16; source: item.modelData.i; isMask: true; color: l.ink }
                            Text { renderType: l.textType; Layout.fillWidth: true; text: l.ctl.t(item.modelData.k); elide: Text.ElideRight; color: l.ink; font.pixelSize: 13 }
                        }
                        MouseArea { id: hit; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: l.ctl.kcDo(item.modelData.a, row.d.id) }
                    }
                }
            }
        }
    }
}
