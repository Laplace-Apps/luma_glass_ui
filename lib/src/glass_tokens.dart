import 'package:flutter/material.dart';

import 'glass_style.dart';

/// The only file that holds a glass number. Every translucent surface in the
/// app resolves through one of these presets; tune the look here and nowhere
/// else. `GlassSurface` reads them, call sites never do. The same goes for the
/// colours of small controls that sit on glass ([chipFill], [chipLine]) — they
/// are tuned against these presets, so they live here too.
abstract final class GlassTokens {
  /// Blur tiers. Every preset uses exactly one of these.
  static const double washBlur = 6;
  static const double panelBlur = 18;
  static const double floatBlur = 28;

  static bool _isLight(ColorScheme cs) => cs.brightness == Brightness.light;

  /// Floating capsule (bottom nav): strong blur, low-alpha white gradient so
  /// content shows through, bright hairline on top, a fainter rim below, soft
  /// drop shadow for lift.
  static GlassStyle floating(ColorScheme cs) {
    final light = _isLight(cs);
    return GlassStyle(
      blur: floatBlur,
      fillGradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: light
            ? [
                Colors.white.withValues(alpha: 0.62),
                Colors.white.withValues(alpha: 0.40),
              ]
            : [
                Colors.white.withValues(alpha: 0.14),
                Colors.white.withValues(alpha: 0.05),
              ],
      ),
      borderColor: Colors.white.withValues(alpha: light ? 0.7 : 0.16),
      borderWidth: 0.8,
      topSpecular: Colors.white.withValues(alpha: light ? 0.9 : 0.4),
      // Real glass catches light on both edges; keep the bottom at roughly a
      // third of the top so it reads as a rim, not a second highlight.
      bottomEdge: Colors.white.withValues(alpha: light ? 0.30 : 0.14),
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: light ? 0.14 : 0.44),
          blurRadius: 28,
          spreadRadius: -6,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  // Light mode's surface is pure white — at 0.76 it fully bleached the
  // blurred wallpaper to invisible (dark mode's near-black surface doesn't
  // have this problem, hence the split). Verified in the simulator: 0.76
  // showed zero trace of a colourful preset; 0.45 keeps its hue and still
  // gives enough wash for text contrast.
  static Color _scrimFill(ColorScheme cs, {double? opacity}) =>
      cs.surface.withValues(alpha: opacity ?? (_isLight(cs) ? 0.45 : 0.72));

  /// App bar wash over the wallpaper — same fill as the body wash plus a
  /// bottom hairline, so the bar reads as a surface with a lower edge like
  /// the capsule does. No top light: the bar's top edge is the physical
  /// screen edge behind the status bar (measured at rows 0–2 on device), so
  /// a specular there is a layer nobody sees. The hairline is onSurface, not
  /// white: white vanishes on light mode's white surface. Pair with
  /// [bodyScrim] to keep the header and body wash at the same opacity.
  static GlassStyle appBarScrim(ColorScheme cs, {double? fillOpacity}) =>
      GlassStyle(
        blur: washBlur,
        fillColor: _scrimFill(cs, opacity: fillOpacity),
        bottomEdge: cs.onSurface.withValues(alpha: 0.08),
      );

  /// App bar over an unwashed wallpaper. The standard dark fill (0.72)
  /// creates a heavy band when the body has no matching [bodyScrim].
  static GlassStyle standaloneAppBarScrim(ColorScheme cs) =>
      appBarScrim(cs, fillOpacity: _isLight(cs) ? 0.45 : 0.28);

  /// Body wash over the wallpaper. Same fill as [appBarScrim], no edges — the
  /// seam between bar and body is drawn once, by the bar.
  static GlassStyle bodyScrim(ColorScheme cs) =>
      GlassStyle(blur: washBlur, fillColor: _scrimFill(cs));

  /// Master-detail card over the shell wallpaper. It is deliberately more
  /// transparent than a modal sheet: the card remains on screen as the main
  /// workspace, so the wallpaper must still read through it as real glass.
  /// Modal sheets and dialogs keep their stronger 0.62 light-mode fill.
  static GlassStyle detailPane(ColorScheme cs) {
    final light = _isLight(cs);
    return GlassStyle(
      // Keep the wallpaper's broad shapes visible like the Duo pane. The
      // modal panel blur is intentionally too strong for this persistent
      // workspace and turns small wallpaper details into a flat wash.
      blur: washBlur,
      fillColor: light
          ? cs.surface.withValues(alpha: 0.22)
          : Colors.white.withValues(alpha: 0.04),
      borderColor: Colors.white.withValues(alpha: light ? 0.66 : 0.14),
      borderWidth: 0.8,
      topSpecular: Colors.white.withValues(alpha: light ? 0.82 : 0.32),
      bottomEdge: Colors.white.withValues(alpha: light ? 0.22 : 0.10),
      shadows: [
        BoxShadow(
          color: cs.shadow.withValues(alpha: light ? 0.14 : 0.36),
          // DetailPaneSurface owns a 12 pt gutter. Keep the shadow's fade
          // inside it so the fold region does not visibly clip the halo.
          blurRadius: 18,
          spreadRadius: -6,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  /// Lighter page wash for a screen whose whole point is the wallpaper (the
  /// onboarding paywall's "the look you picked" page): half the wash blur and
  /// a thinner fill so the preset's pattern stays recognisable. Text on it
  /// must use full `onSurface` (no 0.7 alpha) — measured on Heart Pop light,
  /// the 0.7 text drops under 4.5:1 at this fill.
  static GlassStyle pageWash(ColorScheme cs) => GlassStyle(
    blur: washBlur / 2,
    fillColor: cs.surface.withValues(alpha: _isLight(cs) ? 0.30 : 0.42),
  );

  /// Group photo header: the photo blurred and tinted with the accent.
  static GlassStyle photoWash(ColorScheme cs) =>
      GlassStyle(blur: panelBlur, fillColor: cs.primary.withValues(alpha: 0.4));

  /// FAB context menu: panel glass in both modes. Light mode's surface is
  /// pure white, so anything near opaque reads as a flat white card (0.96 did
  /// — no trace of the wallpaper); 0.62 lets the wallpaper's hue through and
  /// the panel blur keeps the rows legible.
  static GlassStyle menu(ColorScheme cs) {
    final light = _isLight(cs);
    return GlassStyle(
      blur: panelBlur,
      fillColor: cs.surface.withValues(alpha: light ? 0.62 : 0.82),
      shadows: [
        BoxShadow(
          color: cs.shadow.withValues(alpha: 0.22),
          blurRadius: 28,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  /// Bottom sheet (AI capture sheet): panel glass with the capsule's top
  /// light. Light mode deliberately shares [menu]'s fill — light mode's
  /// surface is pure white, so anything above 0.62 bleaches the wallpaper the
  /// sheet is meant to reveal. Dark mode speaks the capsule's ([floating])
  /// language instead: a low-alpha white lift over the blurred backdrop. A
  /// near-black surface fill (the menu's 0.82) made the sheet read as a flat
  /// #111 card over an equally dark editor; the white lift keeps the sheet
  /// separate from a black editor and lets the wallpaper's glow blobs show
  /// through. ([menu] keeps its own 0.82 fill.) No bottom edge: the sheet's
  /// bottom is the screen edge. The shadow is the menu's, mirrored upward,
  /// since the sheet rises from below.
  static GlassStyle sheet(ColorScheme cs) {
    final light = _isLight(cs);
    return GlassStyle(
      blur: panelBlur,
      fillColor: _sheetFillColor(cs),
      fillGradient: _sheetFillGradient(cs),
      topSpecular: Colors.white.withValues(alpha: light ? 0.9 : 0.4),
      shadows: [
        BoxShadow(
          color: cs.shadow.withValues(alpha: 0.22),
          blurRadius: 28,
          offset: const Offset(0, -10),
        ),
      ],
    );
  }

  /// Centred dialog (AI dialogs): the [sheet]'s glass — same fill in both
  /// modes, same top light, no bottom edge, no border — with the shadow
  /// dropping downward and a touch softer, since the dialog floats over the
  /// screen instead of rising from its bottom edge.
  static GlassStyle dialog(ColorScheme cs) {
    final light = _isLight(cs);
    return GlassStyle(
      blur: panelBlur,
      fillColor: _sheetFillColor(cs),
      fillGradient: _sheetFillGradient(cs),
      topSpecular: Colors.white.withValues(alpha: light ? 0.9 : 0.4),
      shadows: [
        BoxShadow(
          color: cs.shadow.withValues(alpha: 0.22),
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ],
    );
  }

  // Shared by [sheet] and [dialog]: light mode fills with the surface at
  // 0.62, dark mode with a low-alpha white lift. Exactly one is non-null.
  static Color? _sheetFillColor(ColorScheme cs) =>
      _isLight(cs) ? cs.surface.withValues(alpha: 0.62) : null;

  static Gradient? _sheetFillGradient(ColorScheme cs) => _isLight(cs)
      ? null
      : LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.06),
          ],
        );

  /// Idle fill of a small chip sitting on glass (e.g. on [sheet]).
  /// Fill of fields, chips and selectable rows on a glass surface. Light
  /// mode is an *inset* tint (onSurface @ 0.045) — a white fill on light
  /// glass measured #EDEDEE on a #DADADA sheet and read as glare
  /// (2026-10-11); dark mode keeps the white lift.
  static Color chipFill(ColorScheme cs) => _isLight(cs)
      ? cs.onSurface.withValues(alpha: 0.045)
      : Colors.white.withValues(alpha: 0.08);

  /// Inset 1 px hairline of an idle glass chip; pairs with [chipFill].
  /// 1 px edge for the same elements: a soft onSurface hairline in light,
  /// a white hairline in dark.
  static Color chipLine(ColorScheme cs) => _isLight(cs)
      ? cs.onSurface.withValues(alpha: 0.08)
      : Colors.white.withValues(alpha: 0.14);
}
