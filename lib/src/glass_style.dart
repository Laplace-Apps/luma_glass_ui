import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Complete description of one translucent surface. Pure data — resolved by
/// `GlassTokens`, painted by `GlassSurface`. Holds no numbers of its own.
@immutable
class GlassStyle {
  const GlassStyle({
    required this.blur,
    this.fillGradient,
    this.fillColor,
    this.borderColor,
    this.borderWidth = 0,
    this.topSpecular,
    this.bottomEdge,
    this.shadows = const [],
  }) : assert(
         (fillGradient == null) != (fillColor == null),
         'Exactly one of fillGradient / fillColor must be set',
       );

  /// Backdrop blur sigma. `0` means no `BackdropFilter` is emitted at all.
  final double blur;

  final Gradient? fillGradient;
  final Color? fillColor;

  final Color? borderColor;
  final double borderWidth;

  /// Peak colour of the 1 px light catch along the top edge. Null = none.
  final Color? topSpecular;

  /// Peak colour of the 1 px light along the bottom edge. Null = none.
  /// Rendered as a fading rim on rounded surfaces and a flat hairline on
  /// rectangular ones (see `GlassSurface`).
  final Color? bottomEdge;

  final List<BoxShadow> shadows;

  bool get hasBlur => blur > 0;

  /// High-contrast variant: no blur, solid [surface] fill; edges and shadows
  /// are kept so the surface still reads as the same shape.
  GlassStyle asOpaque(Color surface) => GlassStyle(
    blur: 0,
    fillColor: surface,
    borderColor: borderColor,
    borderWidth: borderWidth,
    topSpecular: topSpecular,
    bottomEdge: bottomEdge,
    shadows: shadows,
  );
}
