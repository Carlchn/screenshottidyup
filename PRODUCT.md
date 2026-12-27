# Product

<!-- impeccable:product-schema 1 -->

## Platform

macos

## Stack

delegated: native macOS 14+ app built with SwiftUI and AppKit. AppKit handles folder access, Finder reveal, app lifecycle, the file-system watcher and the native window titlebar; Vision performs on-device OCR; ImageIO produces downsampled thumbnails. CoreTransferable supplies the internal album drag payload and the read-only image file representation for dragging out to other apps; on macOS 26 and later the screenshot grid uses the multi-item drag container. On macOS 26 and later the interface uses Apple's native Liquid Glass views and glass effects; older systems get an ultra-thin material fallback. No Electron runtime or server is required.

## Users

A single macOS user whose screenshots accumulate as image files on the Desktop. They want to find and tidy screenshots visually without turning the Desktop into a folder-tree maintenance project.

## Product Purpose

截图册 reads screenshot images already on the Desktop, classifies them automatically, and presents them as a browsable album library. Success means the user can scan, search, re-file, pull up, or drag out a screenshot to another app in a few seconds, and never has to wonder whether organizing it moved or altered the original file.

## Positioning

A read-only view over the Desktop, not another place where screenshots are stored. Album membership, manual category overrides, and search indexes live only in the app's own library; the screenshot files remain untouched in their original folder. When the user explicitly drags a screenshot to another app, the app offers it through a read-only image file representation and the system gives the receiver a copy.

## Operating Context

- Screenshots are normally saved to `~/Desktop` and accumulate there.
- The app opens to all detected desktop screenshots. Smart albums classify each shot into one primary category using on-device OCR, interface keywords, code-like text features, and image colour/layout signals.
- A user can drag one or several shots onto a smart album (manual category override) or a custom album (additive membership). The same operations are available from a context menu and the inspector so drag is never the only route.
- A user can drag one or several shots out to Finder, Preview, Mail, a chat client or another app that accepts image files. On macOS 26+ each selected tile exports its own file; older systems fall back to one image file for the dragged tile.
- New screenshots should appear without restarting the app. Manual rescan is always available.
- The app may be pointed at another folder for testing or for a user who keeps screenshots elsewhere.

## Capabilities and Constraints

- Supported by the system image loader (PNG, JPEG, HEIC, TIFF, WebP, and other ImageIO-readable image formats).
- Default discovery includes screenshot-named images; an optional setting includes every image in the source folder.
- Original image files are never moved, renamed, edited, copied into the app library, or uploaded. Thumbnails are generated in memory. External drag export uses `SentTransferredFile(..., allowAccessingOriginalFile: false)`: the receiver gets a copy, never writable access to the original, and the app library stores no copy.
- Classification and OCR run locally. No account, analytics, network service, or telemetry.
- Library state is stored locally as JSON in Application Support. Losing that file loses only the user's organization, never the screenshots.
- Manual smart-album overrides can be removed to return to automatic classification.
- Deleting a custom album never deletes its screenshots.
- macOS may ask for Desktop folder access on first read. Denial is shown as a recoverable in-app state.

## Brand Commitments

No existing name, logo, or visual identity was supplied. 截图册 / ShotShelf is the working product name chosen for this build.

On 2026-12-27 the user explicitly directed the visual language and spatial composition to use **Liquid Glass**. This supersedes the first pine-and-paper visual world: native glass forms the floating navigation, controls, and inspector; screenshots stay on a crisp, separate content layer. The read-only original-file guarantee, on-device processing, and all organising capabilities remain binding.

The user then refined the direction: keep Liquid Glass, make the style more minimal, and remove blue-purple gradients. The backdrop is therefore a **neutral silver field** with no hue of its own. Colour is reduced to small category index dots and one restrained eucalyptus-teal accent for selection, focus, and primary actions; screenshot imagery is the only other colour on the stage.

The user later sent macOS 26 traffic-light reference images while asking for the overlapping window buttons to be fixed and made Liquid Glass. After a custom glass-disc iteration, the user chose the fully native solution: keep the macOS titlebar traffic lights, do not hide or redraw them, and reserve a clear 42 pt top band for the native titlebar so the glass panes begin below it. The buttons' colours, macOS 26+ Liquid Glass appearance, hover symbols and unfocused appearance are system behaviour; the app defines no traffic-light colour tokens and its sidebar never underlaps the controls.

The user also reported that dragging did nothing. Thumbnail tiles were SwiftUI Buttons, and macOS 15 and later refuse to start a `.draggable` gesture attached to a Button. Tiles are now focusable non-Button surfaces with tap gestures and keyboard/VoiceOver actions, so the drag gesture can begin while click, ⌘/⇧ selection and double-click still work.

## Evidence on Hand

The real Desktop contains screenshot images in the user's environment, but they are private input data. Shipped documentation, tests, and visual review use synthetic screenshots only; no personal screenshot content is embedded in the product or repository.

## Product Principles

1. The Desktop remains the single source of truth; the app is a lens and an index over it.
2. Automatic first, never automatic only: every classification can be overridden and reversed.
3. Drag is a shortcut, not a prerequisite; every organization action has a visible keyboard-accessible alternative.
4. Show the actual screenshot intact, with enough context to recognise it at a glance.
5. Quiet, native, and quick: no ceremony, no account, no cloud.

## Accessibility & Inclusion

The interface uses native macOS controls with visible labels, keyboard focus, VoiceOver-friendly names, 4.5:1 or better body-text contrast in both appearances, non-colour-only category identification, and reduced-motion-safe transitions. Empty, loading, permission, and error states each explain the next step.
