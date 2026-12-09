import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'glass_style.dart';
import 'glass_tokens.dart';

enum _GlassKind {
  floating,
  appBarScrim,
  standaloneAppBarScrim,
  bodyScrim,
  detailPane,
  pageWash,
  photoWash,
  menu,
  sheet,
  dialog,
  readableSheet,
  readableDialog,
}

/// One translucent surface. Every piece of glass in the app is one of the
/// named constructors; callers never pass numbers — those live in
/// [GlassTokens].
///
/// Paint order: shadow → clip → backdrop blur → fill + border → child → edge
/// lights. With no [child] the surface is a pointer-transparent wash that
/// fills its parent (all such call sites give it tight constraints). With a
/// child it sizes to the child. When the resolved style has `blur == 0` no
/// [BackdropFilter] is emitted at all.
///
/// Edge rule: the top light always fades in from both ends. The bottom light
/// fades on a rounded surface (a capsule rim) and is a flat line on a
/// rectangular one (an app bar hairline). Both are inset by the corner radius
/// so they run along the flat part of the edge.
class GlassSurface extends StatelessWidget {
  const GlassSurface.floating({super.key, this.borderRadius, this.child})
    : _kind = _GlassKind.floating,
      _fillOpacityOverride = null;

  const GlassSurface.appBarScrim({super.key, this._fillOpacityOverride})
    : _kind = _GlassKind.appBarScrim,
      borderRadius = null,
      child = null;

  /// Lighter header wash for a page whose body has no [GlassSurface.bodyScrim].
  /// Use [GlassSurface.appBarScrim] when the body has the matching wash.
  const GlassSurface.standaloneAppBarScrim({super.key})
    : _kind = _GlassKind.standaloneAppBarScrim,
      _fillOpacityOverride = null,
      borderRadius = null,
      child = null;

  const GlassSurface.bodyScrim({super.key, this.child})
    : _kind = _GlassKind.bodyScrim,
      _fillOpacityOverride = null,
      borderRadius = null;

  const GlassSurface.detailPane({super.key, this.borderRadius, this.child})
    : _kind = _GlassKind.detailPane,
      _fillOpacityOverride = null;

  const GlassSurface.pageWash({super.key, this.child})
    : _kind = _GlassKind.pageWash,
      _fillOpacityOverride = null,
      borderRadius = null;

  const GlassSurface.photoWash({super.key})
    : _kind = _GlassKind.photoWash,
      _fillOpacityOverride = null,
      borderRadius = null,
      child = null;

  const GlassSurface.menu({super.key, this.borderRadius, this.child})
    : _kind = _GlassKind.menu,
      _fillOpacityOverride = null;

  const GlassSurface.sheet({super.key, this.borderRadius, this.child})
    : _kind = _GlassKind.sheet,
      _fillOpacityOverride = null;

  const GlassSurface.dialog({super.key, this.borderRadius, this.child})
    : _kind = _GlassKind.dialog,
      _fillOpacityOverride = null;

  /// Solid modal surface for forms and text over a dim barrier.
  const GlassSurface.readableSheet({super.key, this.borderRadius, this.child})
    : _kind = _GlassKind.readableSheet,
      _fillOpacityOverride = null;

  /// Solid modal surface for confirmation copy over a dim barrier.
  const GlassSurface.readableDialog({super.key, this.borderRadius, this.child})
    : _kind = _GlassKind.readableDialog,
      _fillOpacityOverride = null;

  /// Test hooks for the edge lights.
  static const Key topSpecularKey = ValueKey('glass_top_specular');
  static const Key bottomEdgeKey = ValueKey('glass_bottom_edge');

  final _GlassKind _kind;
  final double? _fillOpacityOverride;
  final BorderRadius? borderRadius;
  final Widget? child;

  GlassStyle _resolve(ColorScheme cs) => switch (_kind) {
    _GlassKind.floating => GlassTokens.floating(cs),
    _GlassKind.appBarScrim => GlassTokens.appBarScrim(
      cs,
      fillOpacity: _fillOpacityOverride,
    ),
    _GlassKind.standaloneAppBarScrim => GlassTokens.standaloneAppBarScrim(cs),
    _GlassKind.bodyScrim => GlassTokens.bodyScrim(cs),
    _GlassKind.detailPane => GlassTokens.detailPane(cs),
    _GlassKind.pageWash => GlassTokens.pageWash(cs),
    _GlassKind.photoWash => GlassTokens.photoWash(cs),
    _GlassKind.menu => GlassTokens.menu(cs),
    _GlassKind.sheet => GlassTokens.sheet(cs),
    _GlassKind.dialog => GlassTokens.dialog(cs),
    _GlassKind.readableSheet => GlassTokens.sheet(cs).asOpaque(cs.surface),
    _GlassKind.readableDialog => GlassTokens.dialog(cs).asOpaque(cs.surface),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // Flutter has no reduceTransparency; highContrast is the nearest signal.
    final style = MediaQuery.highContrastOf(context)
        ? _resolve(cs).asOpaque(cs.surface)
        : _resolve(cs);
    final radius = borderRadius ?? BorderRadius.zero;
    final rounded = radius != BorderRadius.zero;
    final edgeInset = [
      radius.topLeft.x,
      radius.topRight.x,
      radius.bottomLeft.x,
      radius.bottomRight.x,
    ].reduce(math.max);
    // Content and edge lights sit inside the border, the way Container's
    // decoration padding placed them in the hand-written capsule. Without
    // this the nav items shift by the border width (sub-pixel, but real).
    final borderInset = style.borderColor == null ? 0.0 : style.borderWidth;
    // The Android fold detail pane is the exception: its content must fill
    // the region the fold plan allocated (the plan budgets the pane's
    // interior, and an expanded pane must line up with a reported hinge), so
    // the hairline is drawn over the content instead of insetting it.
    final borderOverContent = _kind == _GlassKind.detailPane;
    final contentInset = borderOverContent ? 0.0 : borderInset;
    final border = style.borderColor == null
        ? null
        : Border.all(color: style.borderColor!, width: style.borderWidth);

    final fill = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: style.fillGradient,
        color: style.fillColor,
        border: borderOverContent ? null : border,
      ),
    );

    Widget surface = Stack(
      // passthrough: the non-positioned child receives the Stack's own
      // constraints, so a wrapped menu keeps its parent's tight width and a
      // childless wash expands under the tight constraints its callers give.
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(child: fill),
        Padding(
          padding: EdgeInsets.all(contentInset),
          child: child ?? const SizedBox.expand(),
        ),
        if (borderOverContent && border != null)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  border: border,
                ),
              ),
            ),
          ),
        if (style.topSpecular != null)
          Positioned(
            top: borderInset,
            left: edgeInset + borderInset,
            right: edgeInset + borderInset,
            child: _EdgeLight(
              key: topSpecularKey,
              color: style.topSpecular!,
              fades: true,
            ),
          ),
        if (style.bottomEdge != null)
          Positioned(
            bottom: borderInset,
            left: edgeInset + borderInset,
            right: edgeInset + borderInset,
            child: _EdgeLight(
              key: bottomEdgeKey,
              color: style.bottomEdge!,
              fades: rounded,
            ),
          ),
      ],
    );

    if (style.hasBlur) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: style.blur, sigmaY: style.blur),
        child: surface,
      );
    }

    surface = rounded
        ? ClipRRect(borderRadius: radius, child: surface)
        : ClipRect(child: surface);

    if (style.shadows.isNotEmpty) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: style.shadows,
        ),
        child: surface,
      );
    }

    if (child == null) {
      surface = IgnorePointer(child: surface);
    }
    return surface;
  }
}

/// A 1 px light along one edge. [fades] draws it as transparent → [color] →
/// transparent; otherwise as a flat line of [color].
class _EdgeLight extends StatelessWidget {
  const _EdgeLight({super.key, required this.color, required this.fades});

  final Color color;
  final bool fades;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          color: fades ? null : color,
          gradient: fades
              ? LinearGradient(
                  colors: [
                    color.withValues(alpha: 0),
                    color,
                    color.withValues(alpha: 0),
                  ],
                )
              : null,
        ),
      ),
    );
  }
}
