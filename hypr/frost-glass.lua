-- Built against the running 0.57.0 ABI. HyprGlass checks the compositor and
-- library versions itself; an incompatible build stays paused after an update.
local library = os.getenv("HOME") .. "/.local/lib/hyprland/0aa6745f705f2c4b0a5004eb019ef76e5bbdb426/hyprglass.so"
local file = io.open(library, "rb")
if file then
    file:close()
    if not hl.plugin.hyprglass then
        pcall(hl.plugin.load, library)
    end
end

if hl.plugin.hyprglass then
    local glass = hl.plugin.hyprglass
    glass.config({
        -- Only shell surfaces: preserve the existing app backgrounds and text.
        enabled = false,
        default_theme = "light",
        default_preset = "frost-shell",
        layers = {
            enabled = true,
            live_resample = true,
            live_resample_fps = 24,
            force_live_resample = false,
        },
    })
    glass.preset("frost-shell", {
        blur_strength = 0.65,
        blur_iterations = 2,
        refraction_strength = 0.55,
        refraction_spread = 0.18,
        chromatic_aberration = 0.08,
        lens_distortion = 0.0,
        edge_thickness_px = 12,
        edge_height = 15,
        fresnel_strength = 0.25,
        specular_strength = 0.25,
        bevel_strength = 0.25,
        bevel_size = 1.6,
        tint_color = 0xffffff12,
        brightness = 1.02,
        contrast = 1.0,
        saturation = 0.95,
        adaptive_boost = 0.08,
    })
    -- Contours follow the separate capsules and the rotating handset, rather
    -- than treating their fullscreen layer surfaces as a single glass sheet.
    for _, namespace in ipairs({ "nucleus:bar", "nucleus:frostIsland", "nucleus:glassGadget", "nucleus:sidebarLeft", "nucleus:audioMixer" }) do
        glass.layer(namespace, { preset = "frost-shell", mask_mode = "contour", mask_threshold = 0.15, mask_feather = 0.10 })
    end
end
