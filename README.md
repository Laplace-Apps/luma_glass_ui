# Luma Glass UI

A Flutter-only collection of glass-inspired surfaces, controls, navigation, and overlays. The visual system began in [NoteTogether](https://notetogether.laplaceapps.com). It uses Flutter's backdrop blur, translucent fills, highlights, and shadows; it does **not** wrap Apple's native Liquid Glass APIs.

## What's included

| Area | Widgets and helpers |
| --- | --- |
| Foundation | `GlassSurface` presets, `GlassStyle`, `GlassTokens`, `GlassInset`, `GlassDivider` |
| Buttons | `GlassButton`, `GlassIconButton`, `GlassFloatingActionButton`, `GlassChip`, `GlassColorSwatch`, `GlassActionTile` |
| Forms | `GlassTextField`, `GlassSearchField`, `GlassCheckbox`, `GlassRadio`, `GlassSwitch`, `GlassSlider`, `GlassRangeSlider`, `GlassStepper`, `GlassSegmentedControl`, `GlassSelect`, `showGlassDatePicker` |
| Content | `GlassCard`, `GlassListTile`, `GlassExpansionTile`, `GlassAppBar`, `GlassAvatar`, `GlassBadge` |
| Navigation | `GlassNavigationDock`, `GlassTabs` |
| Feedback | `GlassProgressBar`, `GlassSpinner`, `GlassStatusBanner`, `showGlassSnackBar` |
| Overlays | `GlassDialog`, `GlassSheet`, anchored `showGlassMenu` |
| Material bridge | `LumaGlassTheme.apply` for app-wide default Material controls |

Surfaces support light and dark themes and switch to an opaque fill when Flutter reports high contrast. All controls use the host app's `ColorScheme`.

## Try the interactive gallery

Try the [live interactive gallery](https://luma-glass-ui.laplaceapps.com/). It shows every public visual component against interchangeable backdrops, with live theme and accent controls. The gallery settings and examples use the glass kit too. Dialogs, sheets, menus, form inputs, date selection, navigation, and feedback can be used in the browser.

```sh
cd example
flutter run -d chrome
```

Build a static site with `flutter build web --release`. The example is also bundled with the package source on pub.dev.

## Install

```sh
flutter pub add luma_glass_ui
```

```dart
import 'package:luma_glass_ui/luma_glass_ui.dart';

GlassCard(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('Hello, glass!'),
      GlassButton(label: 'Continue', onPressed: () {}),
    ],
  ),
);
```

Glass blurs the **content behind** it. Place these widgets above a colorful image, gradient, or page content to see the effect. `GlassSurface` exposes named presets such as `floating`, `detailPane`, `menu`, `sheet`, `dialog`, `bodyScrim`, `appBarScrim`, `pageWash`, and `photoWash`. Use `GlassStyle` and `GlassTokens` when building additional components in the same visual language.

To give an existing Flutter app matching defaults for cards, buttons, fields,
selection controls, menus, dialogs, sheets, navigation and feedback, apply the
Material bridge to each theme:

```dart
MaterialApp(
  theme: LumaGlassTheme.apply(ThemeData.light()),
  darkTheme: LumaGlassTheme.apply(ThemeData.dark()),
  home: const MyHomePage(),
)
```

Material themes can supply translucent fills and outlines, but they cannot add
backdrop blur to arbitrary Material widgets. Use the explicit `GlassSurface`,
`GlassCard`, `GlassDialog` and other Luma widgets for real backdrop glass.

