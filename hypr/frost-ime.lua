-- Frost IME only: keep the existing desktop/window design intact.
hl.config({
    decoration = {
        blur = {
            input_methods = true,
            input_methods_ignorealpha = 0.12,
        },
    },
})

-- On-demand settings window: preserve native alpha and opaque Latte text.
hl.window_rule({
    name = "glass-frost-ime-settings",
    match = { class = "^io[.]github[.]frost-ime[.]Settings$" },
    opacity = "1.0 override 1.0 override",
    force_rgbx = false,
    no_blur = false,
    xray = false,
    border_size = 1,
    border_color = "rgba(ffffff80)",
})
