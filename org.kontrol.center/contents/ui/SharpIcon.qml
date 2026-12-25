import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

// An icon drawn at its real on-screen size, so the panel's Scale setting does not stretch it.
Item {
    id: si
    property var source
    property bool isMask: false
    property color color: "transparent"
    property string fallback: "unknown"
    readonly property real k: Plasmoid.configuration.panelScale / 100
    implicitWidth: 22
    implicitHeight: 22
    Kirigami.Icon {
        width: si.width * si.k
        height: si.height * si.k
        scale: 1 / si.k
        transformOrigin: Item.TopLeft
        roundToIconSize: false
        source: si.source
        fallback: si.fallback
        isMask: si.isMask
        color: si.color
    }
}
