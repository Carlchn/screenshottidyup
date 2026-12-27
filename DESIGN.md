---
name: "截图册 · ShotShelf — Silver Optical Desk"
description: "A minimal native macOS screenshot library: clear Liquid Glass instruments around a neutral silver stage, a muted eucalyptus-teal accent for state, native macOS window controls, and the screenshots as the dominant colour."
colors:
  stage-top: "#F4F4F3"
  stage-mid: "#ECEDEC"
  stage-bottom: "#E4E5E5"
  ambient-light: "#FFFFFF"
  ambient-dark: "#B9BCBE"
  glass-fallback: "#F4F5F5"
  glass-opaque: "#F1F2F2"
  slide-backdrop: "#FFFFFF"
  preview-backdrop: "#161A1A"
  ink: "#171B1B"
  ink-secondary: "#465150"
  ink-tertiary: "#5A6664"
  hairline: "rgba(22, 26, 26, 0.10)"
  hairline-strong: "rgba(22, 26, 26, 0.20)"
  inset-fill: "rgba(22, 26, 26, 0.05)"
  inset-strong: "rgba(22, 26, 26, 0.085)"
  selection-fill: "rgba(255, 255, 255, 0.52)"
  selection-stroke: "rgba(255, 255, 255, 0.86)"
  accent: "#1E766C"
  accent-fill: "#1E766C"
  accent-fill-hover: "#186A61"
  accent-text: "#186A61"
  accent-soft: "#D9ECE8"
  accent-glow: "#72BEB3"
  on-accent: "#FFFFFF"
  focus-ring: "#1E766C"
  warning: "#805610"
  warning-soft: "#FAEBCB"
  danger: "#A43D2D"
  danger-soft: "#FCE1DB"
  brand-top: "#FAFAFA"
  brand-bottom: "#C9CDCF"
  brand-glyph: "#1A1E1F"
  category-work: "#3D6F9E"
  category-chat: "#3C8B79"
  category-web: "#A8792B"
  category-design: "#A85C82"
  category-code: "#6D62A3"
  category-life: "#B2634D"
  category-other: "#6B7680"
typography:
  display:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Display', 'PingFang SC', sans-serif"
    fontSize: "30px"
    fontWeight: 700
    lineHeight: 1.2
    letterSpacing: "0em"
  headline:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Display', 'PingFang SC', sans-serif"
    fontSize: "20px"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "0em"
  title:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Display', 'PingFang SC', sans-serif"
    fontSize: "19px"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "0em"
  body:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'PingFang SC', sans-serif"
    fontSize: "13px"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0em"
  label:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'PingFang SC', sans-serif"
    fontSize: "13px"
    fontWeight: 500
    lineHeight: 1.2
    letterSpacing: "0em"
  caption:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'PingFang SC', sans-serif"
    fontSize: "12.5px"
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "0em"
  small:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'PingFang SC', sans-serif"
    fontSize: "11.5px"
    fontWeight: 400
    lineHeight: 1.3
    letterSpacing: "0em"
  label-small:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'PingFang SC', sans-serif"
    fontSize: "11.5px"
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "0em"
  navigation:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'PingFang SC', sans-serif"
    fontSize: "13.5px"
    fontWeight: 500
    lineHeight: 1.2
    letterSpacing: "0em"
  navigation-active:
    fontFamily: "-apple-system, BlinkMacSystemFont, 'SF Pro Text', 'PingFang SC', sans-serif"
    fontSize: "13.5px"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "0em"
rounded:
  chip: "10px"
  link: "8px"
  row: "14px"
  input: "17px"
  tile: "17px"
  panel: "30px"
  capsule: "999px"
spacing:
  two: "4px"
  gap-mini: "8px"
  pane-gap: "14px"
  inset: "16px"
  group: "20px"
  content: "28px"
  section: "38px"
components:
  button-primary:
    backgroundColor: "{colors.accent-fill}"
    textColor: "{colors.on-accent}"
    typography: "{typography.label}"
    rounded: "{rounded.capsule}"
    padding: "0 16px"
    height: "38px"
  button-primary-pressed:
    backgroundColor: "{colors.accent-fill-hover}"
    textColor: "{colors.on-accent}"
    typography: "{typography.label}"
    rounded: "{rounded.capsule}"
    padding: "0 16px"
    height: "38px"
  button-secondary:
    backgroundColor: "{colors.inset-fill}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.capsule}"
    padding: "0 16px"
    height: "38px"
  button-link:
    backgroundColor: "transparent"
    textColor: "{colors.accent-text}"
    typography: "{typography.label-small}"
    rounded: "{rounded.link}"
    padding: "0 6px"
    height: "28px"
  search-field:
    backgroundColor: "rgba(255, 255, 255, 0.52)"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.capsule}"
    padding: "0 15px"
    height: "44px"
    width: "320px"
  search-field-focus:
    backgroundColor: "rgba(255, 255, 255, 0.52)"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.capsule}"
    height: "44px"
    width: "320px"
  sidebar-item:
    backgroundColor: "transparent"
    textColor: "{colors.ink}"
    typography: "{typography.navigation}"
    rounded: "{rounded.row}"
    padding: "0 11px"
    height: "38px"
  sidebar-item-active:
    backgroundColor: "rgba(255, 255, 255, 0.66)"
    textColor: "{colors.ink}"
    typography: "{typography.navigation-active}"
    rounded: "{rounded.row}"
    padding: "0 11px"
    height: "38px"
  thumbnail-tile:
    backgroundColor: "rgba(255, 255, 255, 0.56)"
    textColor: "{colors.ink}"
    typography: "{typography.caption}"
    rounded: "{rounded.tile}"
    width: "minmax(158px, 220px)"
  inspector-chip:
    backgroundColor: "{colors.inset-strong}"
    textColor: "{colors.ink}"
    typography: "{typography.label-small}"
    rounded: "{rounded.capsule}"
    padding: "0 11px"
    height: "30px"
---

# Design System: 截图册 · ShotShelf — Silver Optical Desk

## Overview

**Creative North Star: "银雾光学台 · Silver Optical Desk"**

截图册 is a native macOS screenshot library built as a calm, neutral room. A silver field carries no hue of its own; the album pane, controls, and inspector are Liquid Glass instruments floating above it; the screenshots are the dominant saturated colour in the room. The interface should feel almost achromatic at a glance, then reveal precise optical edges, capsule controls, and depth as you approach it.

The user first asked for Liquid Glass and spatial composition, then refined the brief: keep Liquid Glass, make it more minimal, and remove blue-purple gradients. This system therefore contains no tinted backdrop, no blue-purple gradient brand mark, and no category-coloured tile background. Colour is reduced to seven small category index dots and one muted eucalyptus-teal accent reserved for actions and state markers. A macOS 26 traffic-light reference briefly pinned custom window-control semantics, but the user ultimately chose the fully native solution: those controls are system-owned and the custom implementation was removed. Neither decision replaced Liquid Glass or reopened the palette.

MacOS 26 and later get native `.glassEffect`, `.glass`/`.glassProminent` controls, and `GlassEffectContainer`. Older systems and Reduce Transparency use an ultra-thin material or opaque neutral fallback with the same layout and contrast. The content layer is never glass: screenshots stay crisp and readable above the material. Native macOS traffic lights remain in the system titlebar; ShotShelf draws no window controls and instead reserves a clear 42 pt top band (`Layout.nativeTitlebarClearance`) so the sidebar and content never underlap them. Their active, hover, and unfocused appearance is macOS behavior — the system Liquid Glass look on macOS 26+, that OS's native look on older systems. Dragging a screenshot out of the app is a supported read-only export: the receiving app gets a system copy, and the original stays in place.

**Key Characteristics:**
- Neutral silver field, graphite in dark appearance; no hue in the backdrop.
- Native Liquid Glass for the floating navigation, app controls, and inspector; native macOS window controls keep the system's own look.
- Capsule chrome, circular icon buttons, and concentric pane and tile radii.
- A clear 42 pt top band reserves the native titlebar so the system traffic lights sit above the panes; no ShotShelf-drawn window controls exist.
- Screenshots sit intact on a neutral translucent 4:3 stage; their own pixels supply the colour.
- One eucalyptus-teal accent, muted category dots, and muted warning/danger status inks; macOS window-control colours are system-owned and outside the product palette.
- Hairline structure, soft neutral shadows, and restrained 120–280 ms state motion.

## Colors

The palette is **Restrained plus neutral**. The field, glass, and type are achromatic or near-achromatic; only interaction, tiny index marks, and muted warning/danger status carry hue. Native macOS window controls are system-owned and outside this palette.

### Primary
- **Eucalyptus Teal** (`accent-fill`, `accent-fill-hover`): primary filled buttons, active inspector toggle, drop-target tint, count badges, and filled selection marks. These fills stay fixed in both appearances; the adaptive `accent` value is separate and lightens in dark appearance. It is deliberately desaturated compared with a typical system blue.
- **Teal Ink** (`accent-text`, `focus-ring`): text links such as Copy and Expand, active search icon, and keyboard focus rings.
- **Mist** (`accent-soft`): the only soft-tint token, used for the privacy lock disc, the active-search count capsule, quiet popover-row hover washes, and small empty/multi-selection illustration washes.

### Secondary
- **Muted Index Marks** (`category-work`, `category-chat`, `category-web`, `category-design`, `category-code`, `category-life`, `category-other`): 6–8.5 pt dots, the 8 pt dot on the scope glyph, and the category-tinted outline and glyph of the Smart-album empty-state badge. Text labels always carry the same information.
- **Semantic Warning and Danger** (`warning`, `warning-soft`, `danger`, `danger-soft`): permission, folder-error, image-analysis failure, validation, and destructive-action states only; paired with an icon, copy, or a disabled action so colour is never the only signal.

### Neutral
- **Silver Stage** (`stage-top`, `stage-mid`, `stage-bottom`): the full-window field in light. Dark appearance uses graphite `#17191B → #090A0B`.
- **Ambient Light and Shade** (`ambient-light`, `ambient-dark`): achromatic, blurred pools behind the glass. They give the material something neutral to lens; they carry no blue, violet, or pink.
- **Glass Fills** (`glass-opaque`, `glass-fallback`, plus native material): opaque popover fields, illustration panes, and the older-OS or Reduce Transparency fallback. On macOS 26 the real material comes from the system.
- **Archive Ink** (`ink`, `ink-secondary`, `ink-tertiary`): primary text, supporting copy, and metadata. All three meet at least 4.5:1 on the light stage and dark graphite.
- **Hairlines and Insets** (`hairline`, `hairline-strong`, `inset-fill`, `inset-strong`): structure inside glass panes and neutral recesses; no opaque grey boxes.

### System Window Chrome
The native macOS traffic lights remain in the system titlebar and are owned by macOS, not ShotShelf. Their red, amber and green; Liquid Glass appearance on macOS 26+; hover symbols; unfocused appearance; geometry; accessibility labels; and shadows all come from the operating system. ShotShelf defines no window-control colour, glyph, or shadow tokens and does not draw, recolour, or overlay these controls. The only thing ShotShelf contributes is layout — the clear 42 pt band that keeps the panes below the titlebar. System-drawn window controls are therefore outside the product palette and its colour rules.

**The Silver Field Rule.** The backdrop contains no hue. Light and shade only. A proposal that adds a blue, violet, pink, or rainbow gradient to the ambient field has left this world. Native system window controls live in the macOS titlebar and are outside this rule and this palette.

**The One Accent Rule.** Teal marks action or state — focus, selection, active navigation, primary action, drop. It is never used to decorate a large tile, a panel, or the background.

## Typography

**Display Font:** SF Pro Display with PingFang SC fallback (macOS system stack)
**Body Font:** SF Pro Text with PingFang SC fallback
**Measurement:** Monospaced digits only for counts, dimensions, and character counters

**Character:** One native family keeps the interface quiet. Scale and weight do the hierarchy: a 30 pt bold album title, 20–22 pt semibold inspector and empty/issue titles, 13.5 pt medium navigation, 13 pt body and controls, and 11–12.5 pt supporting copy. There is no separate display face, no serif, and no decorative tracking.

### Hierarchy
- **Display** (700, 30 pt, 1.2): album title in the stage header. One per view.
- **Headline** (600, 20–22 pt, 1.3): inspector titles, multi-selection titles, and empty/issue titles.
- **Title** (600, 19 pt, 1.25): product name in the rail; filenames use 16 pt semibold in the inspector.
- **Body** (400, 13 pt, 1.5): descriptions, messages, and inspector reasoning. Long copy is capped near 470–500 pt.
- **Navigation** (500, 13.5 pt, 1.2): sidebar rows; selected rows and drop targets rise to semibold (600).
- **Label** (500, 13 pt, 1.2): buttons, capsule controls, and sort text. Section labels are 11 pt semibold with 0.7 pt tracking.
- **Caption** (500, 12.5 pt, 1.3): tile filenames.
- **Small** (400, 11.5 pt, 1.3): dates, category names, helper copy, and OCR excerpts.
- **Label-small** (500, 11.5 pt, 1.3): text links, the inspector status capsule, and header counts.

**The One Family Rule.** The platform sans carries every role. Monospaced digits measure things; they are not a costume.

## Layout

The window is a spatial three-pane composition. The default window is **1360 × 860**; the minimum is **1120 × 720**. The scene keeps `.windowStyle(.hiddenTitleBar)`, so macOS still draws its traffic lights in the system titlebar band at the top of the window. A **16 pt** side and bottom outer inset frames the panes, and a **42 pt** native titlebar clearance (`Layout.nativeTitlebarClearance`) pads the pane stack below that band, so the sidebar and content start **42 pt** from the top and never underlap the system controls. A full-width transparent `WindowDragArea` covers the top **42 pt** so that band stays draggable; the 56 pt top controls row keeps its own drag area.

- **Native titlebar:** the macOS traffic lights remain in the system titlebar above the panes. ShotShelf does not draw, recolour, or overlay them; active, hover, and unfocused appearance is macOS behavior.
- **Left rail:** 236 pt wide, full available height, 30 pt corners; it starts level with the top of the panes. Brand content has 20 pt top padding (18 pt side padding, 14 pt below). The 42 pt titlebar clearance lives once at the root, not inside the rail.
- **Top controls:** a 56 pt tall row over the content column, below the native titlebar band, not inside a large glass bar. Search is a 320 × 44 pt capsule; sort is a native glass capsule (40 pt tall); inspector and settings are 42 pt circular glass controls. Empty space between them remains a window-drag surface.
- **Stage:** the content column begins with 28 pt side padding. The header uses a 46 pt scope glyph, 30 pt title, count capsule, and subtitle. The adaptive grid is **158–220 pt** wide per tile with **18 pt** gaps and **22 pt** row spacing. At the default width it shows five columns without the inspector and four with it. At 1120 pt with the inspector open it resolves to two columns.
- **Inspector:** 312 pt wide, full available height below the controls row, 30 pt corners. Content padding is 20 pt. It is removed from layout when closed and rejoins with a 320 ms smooth glide — insertion opacity + scale 0.96 + 18 pt trailing offset, removal opacity + scale 0.97 — while the grid reflows with the layout animation. Reduce Motion removes the transition.
- **Sheets and Settings:** the album sheet is 460 pt wide with 26 pt content padding; its window measured 460 × 239 pt in QA. Settings is a 600 × 560 pt content area (588 pt native window height) with 20 pt gutters and 14 pt between glass sections.

**The Single Stage Rule.** Navigation belongs to the rail, the open field belongs to the screenshots, and detail belongs to the inspector. No pane borrows another's job, and nothing covers the stage with a giant glass card.

## Elevation & Depth

Depth is optical, not painted. The silver field is flat. Glass panes and controls get their depth from native Liquid Glass refraction, rim light, and a soft neutral shadow. Native macOS window controls keep the system's own elevation and glass behavior in the titlebar and are outside ShotShelf's shadow vocabulary. Screenshots sit on the stage as crisp prints with a neutral shadow that increases on hover; they never receive glass blur. Insets inside glass are tonal — a low-opacity ink or white wash plus a hairline — rather than extra nested glass panes.

### Shadow Vocabulary
- **Glass pane** (`0 14px 24px rgba(26, 28, 28, 0.16)`): the sidebar and inspector over the silver field; on macOS 26 the native glass elevation does the structural work and this shadow adds separation.
- **Glass controls** (native): search, sort, and circular controls follow system Liquid Glass elevation. Below macOS 26, search keeps the neutral panel shadow and buttons fall back to the toned capsule fills.
- **Native window controls** (system-owned, not a ShotShelf token): the macOS titlebar traffic lights keep the elevation and shadow of the running OS in active, hover, and unfocused states; ShotShelf draws and shadows nothing there.
- **Print at rest** (`0 8px 14px rgba(26, 28, 28, 0.22)`): neutral thumbnail wells (`Theme.cardShadow`, radius 14 pt, y 8 pt).
- **Print hovered** (`0 14px 24px rgba(26, 28, 28, 0.28)`, `Theme.hoverShadow`): the same print lifted with a 1.8% scale, radius 24 pt, y 14 pt; Reduce Motion removes the scaling.
- **Overlays** (native): popovers, sheets, and menus use macOS elevation; the custom popover content supplies an opaque neutral field for legibility.

**The Clear Content Rule.** Glass is for instruments; content stays crisp. No thumbnail, OCR excerpt, filename, or metadata block is rendered through a glass blur. Selection uses a teal ring and check mark rather than a coloured glow.

## Shapes

The form language is concentric, rounded and precise. The outer glass panes use **30 pt** corners. Inside them, inputs and tiles use **17 pt**, rows **14 pt**, search/status chips are full **capsules**, and popover rows are **10 pt**. The selected thumbnail adds a 2.4 pt teal ring; a thumbnail's keyboard focus ring is a 2 pt ring placed outside the control's bounds, shown only while the tile is focused and unselected. The two rings are mutually exclusive — a selected tile never draws the focus ring over its selection ring.

Native macOS traffic lights are system-drawn: ShotShelf specifies no window-control disc size, rim, hover-glyph geometry, glass lens, or unfocused ring. The only geometry ShotShelf contributes to the titlebar is the clear **42 pt** top band, which keeps the panes below the system controls. The full-width drag strip in that band stays transparent and square; it is not a panel and has no visible card edge.

The app icon is a silver rounded square (824 px inside a 1024 px canvas, 188 px corner) holding two overlapping white panes and a single teal dot. It echoes the sidebar mark and never uses a coloured gradient. The brand mark is a 38 pt monochrome silver-gradient squircle with a small teal pin. Glyphs come from SF Symbols; no emoji, stock icon set, or bitmap illustration is used. Empty states use the app's own translucent-pane geometry.

## Components

**Preview note:** The component HTML/CSS snippets in `.impeccable/design.json` are light-mode web approximations for documentation preview, not the native SwiftUI truth. Real Liquid Glass materials, dark-appearance colours, and platform controls come from the app.

### Glass Panes
- **Use:** only the sidebar and inspector on macOS 26; fallback material elsewhere.
- **Treatment:** `.glassEffect(.regular, in: RoundedRectangle(cornerRadius: 30))` with a neutral shadow. No tint is applied to the pane, so the silver field shows through unchanged in hue.
- **Reduced transparency:** the helper swaps native glass for an opaque neutral fill and hairline, preserving text contrast and layout.

### Buttons
- **Shape:** capsule; height 38 pt (fallback and inset buttons), 28 pt minimum for link actions.
- **Primary:** `.glassProminent` with the fixed `{colors.accent-fill}` tint; fallback fills `{colors.accent-fill}` with a subtle top rim. Press deepens to `{colors.accent-fill-hover}` and scales to 0.97 in 120 ms. The fill stays fixed in both appearances.
- **Secondary:** `.glass`; fallback is a neutral inset capsule with a hairline and ink label. Disabled state drops to 42% opacity and uses the platform disabled cursor.
- **Circular chrome:** 42 pt native glass circles for the top-row inspector and settings buttons; the active inspector control is a filled teal circle with a white glyph, so its state is unambiguous. These are app controls, separate from the system-owned titlebar controls.
- **Link:** accent-text only, underline on hover, 2 pt focus ring, 28 pt hit height.

### Search and Sort
- **Search:** 320 × 44 pt glass capsule. Leading magnifier, neutral placeholder via an overlay (so it adapts to dark glass), clear button only when non-empty. Focus adds a 1.5 pt `accent-glow` inner stroke.
- **Sort:** native glass capsule button showing “最新优先 / 最早优先 / 文件名”; opens a compact native popover of 33 pt rows with checkmark selection. It never relies on system link blue.
- **Status:** optional glass capsule with a small progress ring and “正在查看文件夹…” during the scan or “正在识别 N 张” during OCR; it appears only while scanning or identifying.

### Sidebar
- **Frame:** floating glass, 236 pt wide, starting level with the top of the panes. Brand row uses the 38 pt mark, 19 pt product name, and a secondary 11.5 pt line; it sits 20 pt below the pane's top edge, with 18 pt side padding and 14 pt below. The 42 pt native titlebar clearance lives once at the root, not inside the rail.
- **Rows:** 38 pt high, 14 pt corners, 11 pt horizontal inset. The leading mark slot is 20 pt: a category dot (8.5 pt with a white rim and a soft tinted halo) for smart albums, or a 13.5 pt SF Symbol for All/Custom.
- **Selected:** a white translucent capsule with a bright hairline and a soft neutral shadow; labels remain ink, counts sit in a small inset capsule. It works in both appearances because the capsule is light over neutral glass.
- **Drop target:** the same capsule tinted with eucalyptus teal, a 1.7 pt teal rim, a soft teal glow, and a trailing arrow/plus icon. Counts use numeric transitions. The row accepts `ShotDragItem` drop payloads and unions their `ids` for internal organisation.
- **My Albums add:** 27 pt circular inset control; context menu offers Rename and Delete, both never touching files.
- **Privacy inset:** a 28 pt mist circle with lock glyph, bold privacy line, and two lines of local-storage copy inside a neutral inset card at the foot.

### Thumbnail Contact Print
- **Well:** neutral translucent 4:3 rectangle, 17 pt corners, 1 px hairline, subtle top-left sheen. The image is aspect-fit inside 5 pt padding and clipped to 12 pt corners; no crop, no glass blur, no category-tinted background.
- **Selection:** 2.4 pt teal outline, 24 pt filled teal check badge with a white rim, and a soft neutral shadow. Hover and selection changes animate over 240 ms snappy; the badge scales from 0.72 with opacity and the ring animates with the tile.
- **Hover:** the print lifts by 1.8% (disabled under Reduce Motion), its shadow rises from `Theme.cardShadow` to `Theme.hoverShadow` (radius 14 → 24 pt, y 8 → 14 pt), and the outline strengthens from hairline to hairline-strong. The hover transition is 240 ms snappy.
- **Thumbnail decode:** grid tiles and the inspector preview both request 512 px thumbnails and share one in-memory cache entry. Repeated in-flight requests for the same thumbnail coalesce into one ImageIO decode. The cache is in memory only; no thumbnail files are written.
- **Selection behavior:** a plain click selects a tile and opens the inspector; clicking the sole selected tile again cancels the selection and closes the inspector. Holding ⌘ or ⇧ toggles the clicked tile in the selection. Plain-clicking another tile while several are selected collapses the selection to that tile. Any path that clears the selection closes the inspector; the no-selection inspector state remains reachable only by opening the inspector manually with nothing selected.
- **Focus ring:** the 2 pt teal keyboard focus ring (corner radius `Layout.tileRadius + 4`, 3 pt outside the tile) is drawn only when the tile is focused and unselected. Selected tiles show only their 2.4 pt teal selection ring, so the two rings never stack. Pointer clicks clear the tile's own keyboard focus and leave no focus ring; Tab focus still shows the focus ring, and Space keeps focus on the tile.
- **Caption:** one-line filename with middle truncation; second row has a 6.5 pt muted category dot, category name, and tertiary date. Caption text sits on the stage, not on glass.
- **Drag source:** each thumbnail is a focusable non-Button `thumbnailSurface` with `.focusable()` and `.focusEffectDisabled()`: `.onTapGesture(count: 2)` opens, `.onTapGesture` selects and clears the tile's keyboard focus (clicking the sole selected tile again cancels), `.onKeyPress(.return)` opens and `.onKeyPress(.space)` selects without clearing focus, and holding ⌘ or ⇧ toggles selection. Accessibility exposes `.isButton`, the default action (select or cancel), named “打开截图 / 在访达中显示” actions, and the hint “单击选择，再次单击取消选择并查看详情，双击打开截图；可拖到左侧相册整理，或拖到其他应用”. `.draggable` is attached to this surface. Since macOS 15, SwiftUI refuses to start `.draggable` attached to a `Button`, which made the earlier Button-wrapped tile silently undraggable; never wrap the drag source in a Button.
- **Drag item:** `ShotDragItem` lives in `ShotShelfCore` and is `Codable`, `Transferable`, `Identifiable`, and `Sendable`. Its `CodableRepresentation` uses the internal UTI `com.carl.shotshelf.shot-reference` (declared in `Info.plist`) and carries the selected ids; the sidebar's `.dropDestination(for: ShotDragItem.self)` unions those ids to file shots into an album.
- **External representation:** the same item offers `FileRepresentation(exportedContentType: .image, shouldAllowToOpenInPlace: false)` and returns `SentTransferredFile(url, allowAccessingOriginalFile: false)` with the original filename as the suggested name. Another app receives a system copy; the source stays exactly where it is and is never writable through the drag.
- **macOS 26 and later:** the grid's `ScrollView` carries `.dragContainer(for:)` and `.dragContainerSelection`, and each tile's non-Button surface carries `.draggable(containerItemID:)` — Apple's ScrollView + LazyVGrid pattern. `LibraryModel.dragItems(for:)` resolves the dragged ids against the full library so every selected tile exports its own image file in one multi-file drag. The system renders the dragged tiles as the drag preview on this path.
- **macOS 14–25:** the fallback is `.draggable(ShotDragItem)` on the same non-Button surface, with the glass drag-preview capsule (44 pt tall, teal-tinted interactive glass, photo glyph) reading “拖动这张截图” for one shot or “拖动 N 张截图” for a multi-selection. This path exports one image file — the primary shot — even though its internal payload carries all selected ids and its preview names the count.
- **Verification note:** the root-cause fix is confirmed in source — `.draggable` now sits on a non-Button surface — but real pointer drags have not been live-replayed in this environment because macOS input-automation approval was unavailable. The presence of SwiftUI drag modifiers is not proof the gesture starts; confirm external and album drags by hand in the built app.

### Inspector
- **Frame:** 312 pt glass pane; header 48 pt with a small inset close circle. Content scrolls beneath the fixed header, separated by a hairline; the header is not an overlay.
- **Preview:** neutral translucent 4:3 well, 18 pt corners, 6 pt inset image, hairline rim, soft print shadow.
- **Identity:** 16 pt semibold filename; capsule status chip with category dot, name, and “自动 · 83% / 手动整理 / 线索不足”.
- **Actions:** `.glassProminent` Reveal, `.glass` Open, and a full-width inset capsule “整理到…” that opens a native popover listing smart and custom albums, current membership checks, Restore Automatic, and Remove from Current Album where applicable.
- **Details:** 20 pt horizontal padding, hairline section rules, 46 pt metadata label column, recessed OCR well with Copy and 9-line/expanded reading, and a tertiary privacy footnote.

### Empty and Issue States
- **Empty:** a neutral radial pool, two rotated translucent pane shapes (one mist-washed), one larger pane with a neutral mini-preview and a small accent dot that follows the category in smart albums, plus a 40 pt badge. The badge is ink-filled for All/Search/Custom and category-outlined with a category glyph for smart albums. Copy stays on the silver field with no card wall.
- **Recovery:** permission and folder issues use one 76 pt tinted circular glyph with a neutral glow, 22 pt title, 13 pt explanation, a 38 pt path capsule, and native glass actions.
- **Loading:** neutral inset header bars and placeholder prints, gently pulsing unless Reduce Motion is on. Analysis runs up to six Vision requests concurrently and prioritises shots in the current display order (visible-first).

### Sheet, Settings and Toast
- **Album sheet:** native macOS sheet over a 460 pt neutral ambient content; 26 pt padding, 46 pt scope glyph, 44 pt input with 17 pt corners, inline counter/error, Glass Cancel and Prominent Create/Save buttons.
- **Settings:** three glass section cards over the same silver field: source path and folder actions, a native switch with teal tint, and data/privacy copy. Section titles are 13 pt medium; helper copy is 11.5 pt secondary.
- **Toast:** floating glass toast with a 44 pt minimum height and 22 pt corners, teal check and ink label, bottom centre, 2.6 s dwell. It enters from below with a subtle scale/fade unless Reduce Motion is on.

**The System Copy Rule.** An external drag hands the receiving app a system copy; the source screenshot stays in place and is never writable through the drag. Inside the app, the drag carries ids for organisation only.

## Do's and Don'ts

### Do:
- **Do** keep the backdrop achromatic. Let the glass reveal the system material through neutral light and shade only.
- **Do** reserve eucalyptus teal for focus, selection, active state, primary action, and drop confirmation.
- **Do** keep screenshots on a crisp content layer, aspect-fit and uncropped, with filenames and metadata outside the well.
- **Do** decode grid and inspector thumbnails at 512 px through the shared in-memory cache, coalescing repeated in-flight requests; never write thumbnail files.
- **Do** use native `.glassEffect`, `.glass`, `.glassProminent`, and `GlassEffectContainer` on macOS 26; preserve the material/opaque fallback for older systems and Reduce Transparency.
- **Do** keep text contrast at 4.5:1 or better in both appearances, use 2 pt keyboard focus rings, and respect Reduce Motion. On thumbnails, show the focus ring only when the tile is focused and unselected.
- **Do** keep every organisation action available without drag — context menu, inspector popover, and keyboard-accessible buttons.
- **Do** keep the local-first promise visible in the rail and inspector.
- **Do** treat dragging a tile to Finder or another app as the supported read-only export: the receiver gets a system copy through `FileRepresentation` with `shouldAllowToOpenInPlace: false` and `allowAccessingOriginalFile: false`, while the original stays where it is.
- **Do** keep the thumbnail's drag source a focusable non-Button surface; preserve single-click select/cancel, double-click open, ⌘/⇧ toggle selection, Return/Space keyboard activation, and VoiceOver `.isButton` plus its default and named actions.
- **Do** keep `.draggable` on the tile surface and `.dragContainer(for:)` / `.dragContainerSelection` on the ScrollView for macOS 26+, with `.draggable(ShotDragItem)` as the older-system fallback.
- **Do** make a plain click on the sole selected thumbnail cancel selection and close the inspector; any path that clears the selection closes the inspector, and ⌘/⇧ toggles membership.
- **Do** give selected tiles their 2.4 pt teal selection ring and reserve the 2 pt keyboard focus ring for unselected focused tiles; pointer clicks clear the tile's focus, Tab focus shows the ring, and the two rings never stack.
- **Do** leave the native macOS traffic lights in the system titlebar and reserve the clear 42 pt top band (`Layout.nativeTitlebarClearance`) so the sidebar and content panes never underlap them.
- **Do** treat the window controls' active, hover, and unfocused appearance as macOS behavior; on macOS 26+ they get the system Liquid Glass look and on older systems that OS's native look, with ShotShelf drawing nothing.

### Don't:
- **Don't** add blue, violet, pink, or rainbow gradients to the field, brand mark, tiles, illustrations, or inspector.
- **Don't** tint thumbnail wells or large panels with category colour; category is a tiny index mark only.
- **Don't** apply a glass blur to screenshots, captions, OCR text boxes, or tables of metadata.
- **Don't** use glass on glass for large regions: sidebar and inspector are the panes; their internal insets are tonal, and native small controls are the only nested glass.
- **Don't** use system link blue for custom text actions; use `LinkTextButton`.
- **Don't** crop screenshots, use emoji as icons, add hard offset shadows or gradient text, add left accent stripes, or introduce coloured glows beyond the documented eucalyptus state glow and the subtle category-dot halo.
- **Don't** make drag the only route to organise, or let search scope become ambiguous — the header names the searched album.
- **Don't** wrap the thumbnail drag source in a SwiftUI `Button`; since macOS 15, `.draggable` attached to a Button silently fails to start the drag.
- **Don't** stack the 2 pt keyboard focus ring over the 2.4 pt selection ring, or let a pointer click leave a focus ring behind on the tile.
- **Don't** leave the inspector open with stale content after selection is cleared; the no-selection inspector is only reachable by opening the inspector manually.
- **Don't** hide or replace the native titlebar traffic lights, overlay ShotShelf-drawn window controls on the sidebar, or add window-control colour, glyph, tint, or shadow tokens; those controls are system-owned.
- **Don't** let a glass pane underlap the native titlebar band, or reuse macOS window-control colours as ShotShelf accents, status, category marks, or decoration.
- **Don't** move, rename, edit, or upload an original screenshot, and don't expose it as a writable file; the only copy is the system copy handed to a receiving app by an external drag.
