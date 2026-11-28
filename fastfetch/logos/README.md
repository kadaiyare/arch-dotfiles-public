# Compact Arch AA

All variants are 11 lines tall and 21 columns wide.
The two-color variants use the configured `$1` color (Latte Pink) for the upper half, and `$2` (Latte Flamingo) for the lower half.
The rainbow variant uses `$1` through `$7`: Latte Pink, Flamingo, Red, Maroon, Peach, Yellow, and Green, without blue hues.

| File | Design |
| --- | --- |
| `arch-outline.txt` | Thin outline with an Arch-style diagonal cut |
| `arch-pixel.txt` | Filled pixel steps |
| `arch-smile.txt` | Outline with a small smiling face |
| `arch-kitty.txt` | Outline with cat ears and whiskers |
| `arch-solid.txt` | Solid block fill with a small Arch-style diagonal cut |
| `arch-shaded.txt` | Solid center with shaded edges |
| `arch-hash.txt` | ASCII slash outline filled with `#` |
| `arch-filled-smile.txt` | ASCII `@` fill with a small face |
| `arch-solid-triangle.txt` | Solid fill with triangular outer edges and arch cutout |
| `arch-shaded-triangle.txt` | Shaded fill with triangular outer edges and arch cutout |
| `arch-braille.txt` | Dense Braille dots, preserving the shape of built-in Arch2 |
| `arch-braille-soft.txt` | The same Arch2 silhouette with a lighter dotted texture |
| `arch-braille-rainbow.txt` | Dense Braille dots with seven Latte color bands, excluding blue hues |

Preview a variant with the current information and colors:

```sh
fastfetch --logo ~/.config/fastfetch/logos/arch-outline.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-pixel.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-smile.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-kitty.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-solid.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-shaded.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-hash.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-filled-smile.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-solid-triangle.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-shaded-triangle.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-braille.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-braille-soft.txt --logo-type file
fastfetch --logo ~/.config/fastfetch/logos/arch-braille-rainbow.txt --logo-type file
```

These commands do not change the active configuration.
