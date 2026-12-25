import QtQuick
import org.kde.plasma.plasmoid
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Wi-Fi expansion page: current connection, password prompt, saved + available networks.
ColumnLayout {
    id: pg
    property var ctl
    readonly property var th: ctl.theme
    readonly property string src: ctl.pageSrc
    readonly property var cur: ctl.wifiCurrent
    property bool showPw: false
    width: parent ? parent.width : 0
    spacing: th.gap

    function ic(f) { return ctl.iconBase + f }

    readonly property var savedList: ctl.wifiNets.filter(function(n) { return n.saved })
    readonly property var availList: ctl.wifiNets.filter(function(n) { return !n.saved })

    // ---- current connection (only when connected)
    Card {
        theme: pg.th; src: pg.src
        visible: pg.cur !== null && ctl.wifiOn
        Text { renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering; text: ctl.t("current_connection"); color: th.textOnOff; font.pixelSize: 16; font.bold: true }
        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            MarqueeText {
                text: pg.cur ? pg.cur.ssid : ""
                color: th.textOnOff; font.pixelSize: 14; font.bold: true
                Layout.maximumWidth: pg.width * 0.4
            }
            MarqueeText {
                Layout.fillWidth: true
                text: pg.cur ? [ctl.wifiIp, pg.cur.signal + "%", pg.cur.band].filter(function(x) { return x !== "" && x !== undefined }).join("  \u2022  ") : ""
                color: th.textOnOff; opacity: 0.85; font.pixelSize: 12
            }
            IconBtn {
                source: pg.ic("circle-x.svg"); filled: true
                tip: ctl.t("disconnect")
                onClicked: ctl.wifiDisconnect()
            }
        }
    }

    // message outside the prompt (company networks, a failed connection to a saved network)
    Text { renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering;
        visible: ctl.wifiPrompt === "" && ctl.wifiMsg !== ""
        text: ctl.wifiMsg
        color: th.textOnPanel; font.pixelSize: 12; font.bold: true
        wrapMode: Text.WordWrap; Layout.fillWidth: true
    }

    // ---- saved + available
    Card {
        theme: pg.th; src: pg.src
        Text { renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering;
            visible: !ctl.wifiOn
            text: ctl.t("wifi_off"); color: th.textOnOff; font.pixelSize: 14; font.bold: true
        }
        Text { renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering;
            visible: ctl.wifiOn && ctl.wifiNets.length === 0
            text: ctl.t("no_networks"); color: th.textOnOff; opacity: 0.8; font.pixelSize: 13
            wrapMode: Text.WordWrap; Layout.fillWidth: true
        }
        Text { renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering; visible: ctl.wifiOn && pg.savedList.length > 0; text: ctl.t("saved"); color: th.textOnOff; font.pixelSize: 16; font.bold: true }
        Repeater {
            model: ctl.wifiOn ? pg.savedList : []
            delegate: NetRow { ctl: pg.ctl; src: pg.src; n: modelData }
        }
        Text { renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering; visible: ctl.wifiOn && pg.availList.length > 0; text: ctl.t("available"); color: th.textOnOff; font.pixelSize: 16; font.bold: true; Layout.topMargin: 4 }
        Repeater {
            model: ctl.wifiOn ? pg.availList : []
            delegate: NetRow { ctl: pg.ctl; src: pg.src; n: modelData }
        }
    }
}
