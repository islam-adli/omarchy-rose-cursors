# Omarchy Rosé Cursors

The rounded Rosé Pine pointer in **24 Omarchy palettes**. Switch from Matte Black to Tokyo Night and the amber outline turns blue. The shape and click point stay the same.

![All 24 palettes, each showing the arrow, hand, text and zoom cursors](preview.png)

Each theme includes **43 shapes** in scalable Hyprcursor and standard XCursor formats. XCursor includes 24, 32, 36, 48 and 64 px. The optional Omarchy hook defaults to **32 px**.

## Install on Omarchy

Run these commands in your desktop session. You need Git and Bash. No sudo or build tools are required.

```bash
git clone https://github.com/islam-adli/omarchy-rose-cursors.git ~/.local/share/omarchy-rose-cursors
cd ~/.local/share/omarchy-rose-cursors
./install.sh --omarchy
```

This links all 24 themes into `~/.local/share/icons`, installs a theme-change hook in `~/.config/omarchy/hooks/theme-set.d/`, and applies the current match using Hyprland and GTK settings. Existing files are skipped. **Keep the checkout in place** because the links point into it.

To reapply the matching cursor at login on Lua-based Omarchy, add this line to `~/.config/hypr/autostart.lua` when using the checkout path above.

```lua
o.launch_on_start(os.getenv("HOME") .. "/.local/share/omarchy-rose-cursors/sync.sh")
```

To change size, replace 32 below with any included size.

```bash
echo 32 > ~/.config/omarchy/rose-cursor-size
~/.local/share/omarchy-rose-cursors/sync.sh
```

If a theme has no matching pack, the previous cursor stays active. Some open apps need to restart before showing a new cursor.

## Other installation options

### Download without Git

[Download the complete pack](https://github.com/islam-adli/omarchy-rose-cursors/releases/latest/download/omarchy-rose-cursors.tar.gz). Extract it to a permanent directory and run the installer there, or copy just one theme.

```bash
mkdir -p ~/.local/share/icons
tar -xzf omarchy-rose-cursors.tar.gz
cd omarchy-rose-cursors
cp -a themes/Rose-nord ~/.local/share/icons/
```

Select **Rose-nord** in your desktop's cursor settings. On Hyprland, try it immediately with `hyprctl setcursor Rose-nord 32`. The manual copy is independent of the extracted folder.

### Install without automatic switching

From the checkout or extracted directory, run **one** of these commands.

```bash
./install.sh                  # Link all themes
./install.sh Rose-tokyo-night # Link one theme
```

Use `ls themes` to see the exact names. For a fixed theme on Lua-based Hyprland, add the following to `~/.config/hypr/hyprland.lua` and log in again.

```lua
hl.env("HYPRCURSOR_THEME", "Rose-tokyo-night")
hl.env("HYPRCURSOR_SIZE", "32")
hl.env("XCURSOR_THEME", "Rose-tokyo-night")
hl.env("XCURSOR_SIZE", "32")
```

## Update or uninstall

For a Git installation, run `git pull --ff-only` from the checkout and repeat your install command to pick up new themes.

To uninstall, remove any startup or environment lines you added above. Select your previous cursor in desktop settings, then run `./install.sh --uninstall` from the same directory. It removes only links pointing to this checkout. Manually copied themes and the optional size file are left in place.

To return to Omarchy's usual Adwaita settings, run the following in your session.

```bash
hyprctl setcursor Adwaita 24
gsettings reset org.gnome.desktop.interface cursor-theme
gsettings reset org.gnome.desktop.interface cursor-size
```

## Make your own palette

Building requires Python 3.11+, Pillow and `rsvg-convert` (Arch packages `python python-pillow librsvg`). The filename determines the theme slug. For automatic switching, match the name printed by `omarchy theme list --folders`.

```bash
cp palettes/nord.toml palettes/my-theme.toml
# Edit the hex colors in palettes/my-theme.toml, then run
python build.py palettes/my-theme.toml
./install.sh Rose-my-theme
```

The accent sets the outline. The background sets the interior, with a light or dark fallback for low contrast. Run `python build.py` to regenerate every palette. Run `./test.sh` to exercise the installer and hook in a temporary home with simulated desktop commands.

## Credits and license

Based on [BreezeX](https://github.com/ful1e5/BreezeX_Cursor), [Rosé Pine cursors](https://github.com/rose-pine/cursors) and [ndom91's Hyprcursor port](https://github.com/ndom91/rose-pine-hyprcursor/tree/4b02963d0baf0bee18725cf7c5762b3b3c1392f1). Original SVGs and hotspot definitions are in `hyprcursors_uncompressed/`. This edition recolors the artwork, builds XCursor equivalents and adds theme switching for [Omarchy](https://github.com/basecamp/omarchy). Independent community project.

Distributed under the [GNU GPL v3](LICENSE).
