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

Surfaces support light and dark themes and switch to an opaque fill when Flutter reports high contrast. All controls use the host app's `ColorScheme`.

## Try the interactive gallery

The example is a Flutter web app. It shows every public visual component against interchangeable backdrops, with live theme and accent controls. The gallery settings and examples use the glass kit too. Dialogs, sheets, menus, form inputs, date selection, navigation, and feedback can be used in the browser.

```sh
cd example
flutter run -d chrome
```

Build a static site with `flutter build web --release`. Host `example/build/web` on any static web host. The example is also bundled with the package source on pub.dev. A public gallery URL will be added after hosting is configured.

## Install

After the first pub.dev release:

```sh
flutter pub add luma_glass_ui
```

Until then, use a path dependency from this repository.

```yaml
dependencies:
  luma_glass_ui:
    path: packages/luma_glass_ui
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

## Status

This is an initial package candidate. The gallery and API are implemented locally; pub.dev publishing and public site hosting have not happened yet.
