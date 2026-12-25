import QtQuick
import org.kde.plasma.plasmoid

// Text that is cut off with "..." when it does not fit, and scrolls from right to left while the mouse is over it
// (or over `forceHover`, e.g. the whole button), so the full text can be read.
Item {
    id: m
    property string text: ""
    property color color: "white"
    property alias font: lbl.font
    property int horizontalAlignment: Text.AlignLeft
    property int style: Text.Normal
    property color styleColor: "transparent"
    property bool forceHover: false
    readonly property bool overflow: lbl.implicitWidth > m.width + 0.5
    property var cycle: []          // several names: shown one by one, sliding up, while hovered
    property int idx: -1
    readonly property bool cycling: (hh.hovered || forceHover) && cycle.length > 1
    readonly property bool scrolling: (hh.hovered || forceHover) && overflow && !cycling

    implicitWidth: lbl.implicitWidth
    implicitHeight: lbl.implicitHeight
    clip: true

    Text { renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering;
        id: lbl
        text: (m.cycling && m.idx >= 0) ? m.cycle[m.idx % m.cycle.length] : m.text
        color: m.color
        textFormat: Text.PlainText
        style: m.style
        styleColor: m.styleColor
        horizontalAlignment: m.horizontalAlignment
        width: m.scrolling ? implicitWidth : m.width
        elide: m.scrolling ? Text.ElideNone : Text.ElideRight
    }
    HoverHandler { id: hh }

    SequentialAnimation {
        running: m.cycling
        loops: Animation.Infinite
        NumberAnimation { target: lbl; property: "y"; to: -m.height; duration: 160 }
        ScriptAction { script: m.idx = (m.idx + 1) % m.cycle.length }
        PropertyAction { target: lbl; property: "y"; value: m.height }
        NumberAnimation { target: lbl; property: "y"; to: 0; duration: 160 }
        PauseAnimation { duration: 1300 }
    }
    onCyclingChanged: if (!cycling) { idx = -1; lbl.y = 0 }

    SequentialAnimation {
        running: m.scrolling
        loops: Animation.Infinite
        PauseAnimation { duration: 350 }
        NumberAnimation {
            target: lbl; property: "x"
            to: -(lbl.implicitWidth - m.width) - 4
            duration: Math.max(900, (lbl.implicitWidth - m.width) * 28)
        }
        PauseAnimation { duration: 700 }
        NumberAnimation { target: lbl; property: "x"; to: 0; duration: 250 }
    }
    onScrollingChanged: if (!scrolling) lbl.x = 0
}
