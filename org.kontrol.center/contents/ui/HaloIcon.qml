import QtQuick
import QtQuick.Window
import QtQuick.Effects
import org.kde.kirigami as Kirigami

// A one-color icon that stays readable on a see-through panel (soft contrasting shadow around it).
Item {
    id: hi
    property var theme
    property url source
    property color color: "white"
    property real iconOpacity: 1.0
    implicitWidth: 24
    implicitHeight: 24

    SharpIcon {   // hidden copy, only the source of the halo
        id: base
        anchors.fill: parent
        source: hi.source
        isMask: true
        color: hi.color
        layer.enabled: true
        layer.smooth: true
        layer.textureSize: Qt.size(Math.ceil(width * k * Screen.devicePixelRatio), Math.ceil(height * k * Screen.devicePixelRatio))
        visible: false
    }
    MultiEffect {
        anchors.fill: base
        source: base
        visible: hi.theme ? hi.theme.legible : false
        opacity: hi.iconOpacity
        shadowEnabled: visible
        shadowColor: hi.theme ? hi.theme.haloColor : "black"
        shadowOpacity: 1.0
        shadowBlur: 0.6
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
        shadowScale: 1.12
    }
    SharpIcon {   // the icon you see: not passed through any effect, so it stays sharp
        anchors.fill: parent
        source: hi.source
        isMask: true
        color: hi.color
        opacity: hi.iconOpacity
    }
}
