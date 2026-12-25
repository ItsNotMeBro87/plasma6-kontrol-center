import QtQuick
import org.kde.plasma.plasmoid

// Text that stays readable on a see-through panel: when the panel is see-through (and the option is on) the glyphs get a thin outline in the opposite shade.
Text {
    renderType: Plasmoid.configuration.panelScale === 100 ? Text.QtRendering : Text.CurveRendering
    property var theme
    style: (theme && theme.legible) ? Text.Outline : Text.Normal
    styleColor: theme ? theme.haloColor : "transparent"
}
