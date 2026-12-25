import QtQuick
import org.kde.plasma.plasmoid
import QtQuick.Layouts
import QtQuick.Effects
import org.kde.kirigami as Kirigami

// Slider bar: click or drag to set, mouse wheel to nudge. At 0 the filled bar disappears completely.
Rectangle {
    id: s
    property var theme
    property real value: 0
    property real step: 0.05
    property url iconSource
    property string label: ""
    property bool iconClickable: false
    property bool dragging: false
    property real dragValue: 0
    property color trackColor: theme.offColor
    readonly property real shown: dragging ? dragValue : value
    readonly property bool percentShown: theme.sliderPercent === "always"
                                         || (theme.sliderPercent === "hover" && (ma.containsMouse || dragging))
    property bool muted: false     // keeps the level, drawn greyed out
    readonly property color fillColor: muted ? Qt.hsla(Math.max(0, theme.litColor.hslHue), theme.litColor.hslSaturation * 0.15, theme.litColor.hslLightness, 1) : theme.litColor
    signal moved(real v)
    signal iconClicked()

    Layout.fillWidth: true
    Layout.preferredHeight: 42
    radius: theme.sliderRadius
    color: trackColor

    // optional shadow (drawn behind the bar)
    Rectangle { id: shSrc; anchors.fill: parent; radius: s.radius; color: s.trackColor; layer.enabled: true; visible: false }
    MultiEffect {
        z: -1
        anchors.fill: shSrc
        source: shSrc
        visible: s.theme.btnShadowOn
        shadowEnabled: s.theme.btnShadowOn
        shadowColor: s.theme.btnShadowCol
        shadowBlur: s.theme.btnShadowBlur
        shadowOpacity: 0.75
        shadowVerticalOffset: 2
    }

    // Icon, percentage and label. Drawn twice: in the track ink, and again clipped to the filled part in the lit ink,
    // so they stay readable while the bar passes under them.
    component Face: Item {
        id: face
        property color ink
        property Item bar
        width: face.bar.width
        height: face.bar.height
        SharpIcon {
            source: face.bar.iconSource
            isMask: true
            color: face.ink
            width: 22; height: 22
            x: 12
            anchors.verticalCenter: parent.verticalCenter
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Text {
                renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering
                visible: face.bar.label !== ""
                text: face.bar.label
                color: face.ink
                opacity: 0.8
                font.pixelSize: 11
                font.bold: true
                elide: Text.ElideRight
                width: Math.min(implicitWidth, face.bar.width * 0.45)
            }
            Text {
                renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering
                visible: face.bar.percentShown
                text: Math.round(face.bar.shown * 100) + "%"
                color: face.ink
                font.pixelSize: 11
                font.bold: true
            }
        }
    }
    Face { bar: s; ink: s.theme.textOnOff }
    Item {   // the fill: cut off at the exact value, following the rounded left end of the bar
        width: s.width * Math.max(0, Math.min(1, s.shown))
        height: s.height
        clip: true
        Rectangle { width: s.width; height: s.height; radius: s.radius; color: s.fillColor }
        Face { bar: s; ink: s.theme.textOnOn }
    }
    Rectangle {   // border on top, so it is not hidden by the filled part
        anchors.fill: parent
        radius: s.radius
        color: "transparent"
        border.width: s.theme.btnBorderW
        border.color: s.theme.btnBorderCol
        visible: s.theme.btnBorderW > 0
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        property bool iconPress: false     // pressed on the icon: a click mutes, a drag sets the value
        property real pressX: 0
        cursorShape: Qt.PointingHandCursor
        preventStealing: true     // a scrolling panel must not take over a slider drag
        function update(mx) {
            var v = Math.max(0, Math.min(1, mx / s.width))
            if (v < 0.01) v = 0
            s.dragValue = v
            s.moved(v)
        }
        onPressed: function(m) {
            pressX = m.x
            iconPress = s.iconClickable && m.x < 46
            if (iconPress) return
            s.dragging = true
            update(m.x)
        }
        onPositionChanged: function(m) {
            if (iconPress && Math.abs(m.x - pressX) > 4) { iconPress = false; s.dragging = true }
            if (s.dragging) update(m.x)
        }
        onReleased: { if (iconPress) s.iconClicked(); iconPress = false; s.dragging = false }
        onCanceled: { iconPress = false; s.dragging = false }
        onWheel: function(w) {
            var dir = w.angleDelta.y > 0 ? 1 : (w.angleDelta.y < 0 ? -1 : 0)
            if (dir !== 0) {
                var v = Math.max(0, Math.min(1, Math.round((s.shown + dir * s.step) * 100) / 100))
                s.moved(v)
            }
            w.accepted = true
        }
    }
}
