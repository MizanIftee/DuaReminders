# Mercy Window App Icon

Selected design: orange Mercy Window (concept B). Prepared with the built-in image-generation tool. Original preview: `../icon-concepts/02-mercy-window-v1.png`.

Production master: `mercy-window-mac-master.png`. Its transparent outer margins preserve the rounded tile shape in the Mac Dock and Finder. The ten derived PNG files in `DuaReminders/Resources/Assets.xcassets/AppIcon.appiconset` cover 16, 32, 128, 256 and 512 points at 1x and 2x. `DuaReminders.icns` is the compiled macOS icon from the version 1.2 app build.

To regenerate a PNG size from this master:

```sh
sips -z 1024 1024 design/app-icon/mercy-window-mac-master.png --out DuaReminders/Resources/Assets.xcassets/AppIcon.appiconset/mac-512@2x.png
```

## Background Preparation Prompt

Use case: background-extraction. Input image: the edit target is the selected orange Mercy Window macOS app icon. Make a precise production background-removal edit only. Remove the light gray/white presentation backdrop OUTSIDE the rounded terracotta-orange icon tile and remove the large cast shadow outside that tile, replacing those exterior pixels with genuine transparent alpha. Preserve the entire orange rounded-square tile, its exact outline, position and size, its softly sculpted depth and texture. Preserve every part of the ivory ribbon arch, open-book form, warm gold illuminated center, existing highlights, internal shadows, proportions, and colors. The ivory symbol INSIDE the orange tile must stay fully opaque, it is not background. Do not redraw, redesign, add anything, recolor, crop the tile or change the emblem. Keep equal transparent margins and the existing straight-on square composition. The result is the same selected icon as a clean transparent PNG ready for a Mac application icon. No text or additional elements.

## Edge Cleanup Prompt

Use case: background-extraction. Edit target: this orange Mercy Window application icon PNG. Fix only the exterior transparency. There are unwanted bright RED flecks in the transparent margins, especially above the top edge, beside the left edge, and along the perimeter. Erase ALL of those red flecks and EVERY disconnected exterior pixel. Everything outside the smooth rounded-square orange tile silhouette must be completely transparent alpha zero, with a clean antialiased edge. Keep the entire connected orange rounded-square tile and all of its interior artwork IDENTICAL: ivory arch, open book, gold inner light, orange color, relief, details, proportions and positioning. Do not remove ivory or gold inside the tile. Do not add shadows outside the tile. Do not place red, black, white, a checkerboard or any solid color in the background. Genuine clean transparent PNG, zero colored speckles anywhere in the outer margins. This is precise edge cleanup, not a redesign.
