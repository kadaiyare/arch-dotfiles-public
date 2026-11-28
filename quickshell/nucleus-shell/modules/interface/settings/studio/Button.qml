import QtQuick
import qs.config
import qs.modules.components as Components

Components.StyledButton {
    implicitHeight: 42
    radius: 15
    base_bg: usePrimary ? GlassStyle.tint(Appearance.m3colors.m3primary, 0.20) : GlassStyle.tint(Appearance.m3colors.m3primary, 0.075)
    base_fg: Appearance.m3colors.m3onSurface
    hover_bg: GlassStyle.tint(Appearance.m3colors.m3primary, 0.24)
    pressed_bg: GlassStyle.tint(Appearance.m3colors.m3primary, 0.30)
}
