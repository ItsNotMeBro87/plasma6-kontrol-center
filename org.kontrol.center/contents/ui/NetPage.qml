import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid

// Networks page: Wired, Wi-Fi, Hotspot, VPN, Bluetooth internet. With vpnOnly it is the VPN button's page.
ColumnLayout {
    id: pg
    property var ctl
    property string only: ""        // "" = all sections, "vpn", "hotspot" or "wired"
    readonly property bool all: only === ""
    readonly property var th: ctl.theme
    readonly property string src: ctl.pageSrc
    property string shownPw: ""
    readonly property int textType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering
    width: parent ? parent.width : 0
    spacing: th.gap

    component Head: Text {
        property var page
        renderType: page.textType; color: page.th.textOnOff; font.pixelSize: 16; font.bold: true
        Layout.fillWidth: true
    }
    component Note: Text {
        property var page
        renderType: page.textType; color: page.th.textOnOff; opacity: 0.8; font.pixelSize: 13
        wrapMode: Text.WordWrap; Layout.fillWidth: true
    }
    component Line: RowLayout {
        id: ln
        property var page
        property var c
        Layout.fillWidth: true
        spacing: 8
        MarqueeText { Layout.fillWidth: true; text: ln.c.name; color: ln.page.th.textOnOff; font.pixelSize: 14; font.bold: true }
        TextBtn {
            theme: ln.page.th; outlined: ln.c.active
            text: ln.page.ctl.netBusy === ln.c.uuid ? ln.page.ctl.t("connecting") : ln.page.ctl.t(ln.c.active ? "disconnect" : "connect")
            enabledBtn: ln.page.ctl.netBusy === ""
            onClicked: ln.page.ctl.netSet(ln.c.uuid, !ln.c.active)
        }
    }

    Note { page: pg; visible: pg.ctl.netMsg !== ""; text: pg.ctl.netMsg; color: "#ff7b72"; opacity: 1 }

    Card {
        theme: pg.th; src: pg.src
        visible: pg.all || pg.only === "wired"
        Head { page: pg; text: pg.ctl.t("net_wired") }
        Note { page: pg; visible: pg.ctl.netOf("wired").length === 0; text: pg.ctl.t("net_nothing") }
        Repeater { model: pg.all || pg.only === "wired" ? pg.ctl.netOf("wired") : []; delegate: Line { page: pg; c: modelData } }
    }

    // Wi-Fi: the same page as the Wi-Fi button, so passwords and saved networks behave the same
    RowLayout {
        visible: pg.all
        Layout.fillWidth: true
        Text { renderType: pg.textType; text: "Wi-Fi"; color: pg.th.textOnPanel; font.pixelSize: 16; font.bold: true; Layout.fillWidth: true }
        ToggleSwitch { theme: pg.th; small: true; checked: pg.ctl.wifiOn; onToggled: pg.ctl.toggleWifi() }
    }
    Loader {
        active: pg.all
        visible: active
        Layout.fillWidth: true
        sourceComponent: WifiPage { ctl: pg.ctl }
    }

    RowLayout {   // on the Hotspot page only; the Networks page already has a Wi-Fi switch
        visible: pg.only === "hotspot"
        Layout.fillWidth: true
        Text { renderType: pg.textType; text: "Wi-Fi"; color: pg.th.textOnPanel; font.pixelSize: 16; font.bold: true; Layout.fillWidth: true }
        ToggleSwitch { theme: pg.th; small: true; checked: pg.ctl.wifiOn; onToggled: pg.ctl.toggleWifi() }
    }

    Card {
        theme: pg.th; src: pg.src
        visible: pg.all || pg.only === "hotspot"
        Head { page: pg; text: pg.ctl.t("net_hotspot") }
        Note { page: pg; visible: !pg.ctl.netAp && pg.ctl.netHotspots.length === 0; text: pg.ctl.t("net_no_ap") }
        Repeater {
            model: pg.all || pg.only === "hotspot" ? pg.ctl.netHotspots : []
            delegate: ColumnLayout {
                id: hs
                required property var modelData
                Layout.fillWidth: true
                Line { page: pg; c: hs.modelData }
                RowLayout {
                    visible: hs.modelData.password !== ""
                    Layout.fillWidth: true
                    Note { page: pg; text: pg.shownPw === hs.modelData.uuid ? hs.modelData.password : "••••••••" }
                    IconBtn { source: pg.ctl.iconBase + (pg.shownPw === hs.modelData.uuid ? "eye-off.svg" : "eye.svg"); color: pg.th.textOnOff; iconSize: 20; tip: pg.ctl.t("show_password"); onClicked: pg.shownPw = pg.shownPw === hs.modelData.uuid ? "" : hs.modelData.uuid }
                }
                RowLayout {
                    TextBtn { theme: pg.th; text: pg.ctl.t("net_rename"); onClicked: pg.ctl.netDialog("rename", hs.modelData.uuid) }
                    TextBtn { theme: pg.th; text: pg.ctl.t("net_change_pw"); onClicked: pg.ctl.netDialog("password", hs.modelData.uuid) }
                }
            }
        }
        TextBtn { theme: pg.th; visible: pg.ctl.netAp && pg.ctl.netHotspots.length === 0; text: pg.ctl.t("net_create"); enabledBtn: pg.ctl.netBusy === ""; onClicked: pg.ctl.toggleHotspot() }
    }

    Card {
        theme: pg.th; src: pg.src
        visible: pg.all || pg.only === "vpn"
        Head { page: pg; text: "VPN" }
        Note { page: pg; visible: pg.ctl.netOf("vpn").length === 0; text: pg.ctl.t("net_no_vpn") }
        Repeater {
            model: pg.all || pg.only === "vpn" ? pg.ctl.netOf("vpn") : []
            delegate: ColumnLayout {
                id: vp
                required property var modelData
                readonly property bool isDefault: Plasmoid.configuration.defaultVpn === modelData.uuid
                Layout.fillWidth: true
                Line { page: pg; c: vp.modelData }
                TextBtn { theme: pg.th; outlined: vp.isDefault; text: pg.ctl.t(vp.isDefault ? "net_default" : "net_make_default"); onClicked: Plasmoid.configuration.defaultVpn = vp.modelData.uuid }
            }
        }
    }

    Card {
        theme: pg.th; src: pg.src
        visible: pg.all
        Head { page: pg; text: pg.ctl.t("net_bt") }
        Note { page: pg; visible: pg.ctl.netOf("bt").length === 0; text: pg.ctl.t("net_bt_none") }
        Repeater { model: !pg.all ? [] : pg.ctl.netOf("bt"); delegate: Line { page: pg; c: modelData } }
        TextBtn { theme: pg.th; text: pg.ctl.t("net_pair"); onClicked: pg.ctl.openPage("bluetooth", "large") }
    }
}
