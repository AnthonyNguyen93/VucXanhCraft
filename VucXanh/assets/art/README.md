# Vực Xanh art assets

The game uses the processed WebP textures in this directory. The sprite sheets were generated using the built-in ImageGen tool. Transparent frames retain alpha. The timber, canvas and stone materials use the corresponding swatches on the existing 3D geometry.

Palm fronds, branching coral, reef fish and several pickups are generated as low-poly meshes in the Godot source.

## ImageGen prompts

### hands

```text
Use case: stylized-concept. Create a transparent game-sprite atlas for an original Vietnamese first-person survival game. EXACT 2 columns by 2 rows, four equal square cells with ample empty gutters between objects, all on actual transparent alpha, no labels or dividing lines. A consistent first-person RIGHT hand and forearm wearing a fitted dark petrol-blue neoprene fingerless dive glove with subtle warm brass stitching and stitched cuff, rendered as a polished stylized 3D low-poly game prop with broad facets, restrained painterly texture, convincing volume, warm skin exposed on knuckles, matte surfaces and clearly recognizable shapes. Top-left: relaxed open hand angled upward and inward, palm mostly away from camera, neutral usable idle pose. Top-right: the same right hand firmly holding a chunky handmade dark-teal diving torch with brass ring, lens at upper-left of pose angled slightly towards center; no light ray. Bottom-left: the same right hand holding a handheld salvage cutter, coral-orange painted body with dark grip and two brass electrodes pointed upper left; compact industrial underwater rescue tool, no pistol trigger, no beam or sparks. Bottom-right: the same right hand holding a rolled-open cream blueprint with a small cyan house diagram and dark edges. Entire hand, object and extended wrist in each cell, independent and separated, angled diagonally from lower right toward upper left, designed to be placed as lower-right foreground in a first-person video game. Sheet rendering consistency: soft tropical daylight with thin teal shadow and ivory rim highlights, adult illustrated survival adventure, deliberately polished, no realistic photos, no text, no fake checkerboard, no outline stroke, no backdrop, no scenery, true transparency. 1:1 square image.
```

### items

```text
Use case: stylized-concept. Original survival game inventory props sprite atlas on actual transparent alpha. Precisely a 4-column by 4-row uniform 16-cell contact sheet, with EACH object centered in its cell with a 15 percent margin, independent silhouettes with no overhang into another cell, NO text, NO boxes, NO backgrounds. Exact reading order: row 1 driftwood branch, two smooth slate pebbles, tied bundle of flax fibers, cracked green coconut; row 2 whole fresh silver blue fish, grilled fish with char lines on a skewer, clear capped teal drinking-water flask, bent oxidized orange copper scrap; row 3 short coiled charcoal rubber hose, 3-point pale blue quartz cluster, salmon-orange branching coral sample, compact brass and teal industrial cutter module with a red connector; row 4 dark metal radio signal core with small luminous cyan glass center, pair of teal swim fins, olive and sand canvas diving backpack, pressurized dive air tank with bronze valve and cream stripe. High-quality stylized 3D low-poly with soft broad facets and fine painted detail, slightly isometric collectible props, recognizable at 44 pixels, cohesive warm ivory highlights and faint blue dark edges. Polished game-ready graphic, no frames, no drop shadow outside the props, no letters, no sparkles, no checkerboard, no raw photography. 1:1 square atlas.
```

### texture

```text
Use case: stylized-concept. Texture atlas for an original tropical island and sunken wreck survival game, EXACT 2 x 2 checker grid where the four square materials are flush edge to edge with no margins, no grids, no text. Material texture swatches, orthographic straight-on flat BASE COLOR albedo, diffuse even lighting, no perspective, no objects. Top-left: clean warm golden-brown island pier wooden planks laid horizontally with four to five broad planks across the square, beveled painted grain and sparse metal nail marks, muted clear handcrafted color. Top-right: sunken ship timber, horizontal teal-brown aged planks, worn sea-green glaze, subtle darker cracks and bleached wood, lightly weathered and readable. Bottom-left: cream woven sail canvas with gentle fine weave, broad ivory color with very subtle variation, no seams, no folds. Bottom-right: dark blue-gray reef stone, gouache grain, broad muted teal and gray variation, a few fine stratified marks, no huge outline. Consistent original soft low-poly game art, like hand-painted materials for models under video-game lighting. No borders or labels, no watermarks, no items, no transparent portions, clean square atlas.
```


### Lagoon and hunting food

ImageGen created the split-level island and shipwreck scene in `lagoon.webp` and a transparent five-column food sheet. The top row contains raw boar, venison, squid, octopus and shark. The bottom row contains their grilled counterparts. Each icon is packaged as a 160 × 160 WebP with alpha. The HUD draws the menu title, controls and compass separately. Food identifiers in GameConfig map to `icon_raw_*` and `icon_roasted_*` in inventory, recipes and the quick meal slot.
