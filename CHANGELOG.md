## 0.2.3

- Add `GlassSurface.standaloneAppBarScrim` for readable, lighter headers over
  unwashed wallpaper while retaining the paired app bar and body scrim look.

## 0.2.2

- Add solid `GlassDialog.opaque`, `GlassSheet.opaque`, and readable modal surface
  presets for copy and forms shown over dim barriers.
- Let `showGlassSheet(solidSurface: true)` paint a solid background for plain
  sheet content, and allow custom dialog and sheet barrier colors.
- Keep standard Material dialogs and bottom sheets opaque when using
  `LumaGlassTheme.apply`.

## 0.2.1

- Keep text actions unframed and list rows transparent inside glass parents,
  avoiding nested fills in dialogs, settings, and grouped cards.

## 0.2.0

- Added `LumaGlassTheme.apply` to style Flutter's standard Material controls
  consistently alongside explicit glass surfaces.

## 0.1.0

- Initial Flutter-only glass UI kit extracted from NoteTogether's visual system.
- Added glass surfaces, buttons, chips, text fields, checkboxes, radios, switches, sliders, range sliders, steppers, segmented controls, select menus, and a date picker.
- Added cards, list rows, expansion panels, avatars, badges, app bars, tabs, navigation dock, progress indicators, banners, snackbars, menus, sheets, and dialogs.
- Added an interactive web gallery whose own controls use the glass kit.
