import 'package:flutter/material.dart';

import 'glass_tokens.dart';

/// The glass look of a text field inside a glass sheet or dialog.
///
/// `GlassSheet` and `GlassDialog` apply it to their content (content, notice,
/// action and link — not the header, chips or footer), and `GlassSheetFrame`
/// to its child and footer, so every field on the glass is glass by default: the chip fill and hairline of the other small
/// controls on the glass, a 14 px radius and an accent outline on focus.
/// Fields with an explicit decoration (the transcript / paste fields) keep
/// their own look for whatever they set.
///
/// Floating labels stay: a filled form (merchant name, payment details) needs
/// its labels once the fields hold values. Only colours are set on the text
/// styles (labels, hint, counter), so sizes keep following the theme's text
/// scale. [secondaryText] is the semantic `onSurfaceSecondary`, passed in
/// because this function has no `BuildContext`.
///
/// Returns the data object rather than the `InputDecorationTheme` widget:
/// `ThemeData.inputDecorationTheme` stores an [InputDecorationThemeData].
InputDecorationThemeData glassInputDecorationTheme(
  ColorScheme cs, {
  required Color secondaryText,
}) {
  final line = GlassTokens.chipLine(cs);
  OutlineInputBorder outline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  // The label keeps the error colour when the field shows an error text, as
  // the Material default does; otherwise it stays muted, focused or not.
  final labelStyle = WidgetStateTextStyle.resolveWith(
    (states) => TextStyle(
      color: states.contains(WidgetState.error) ? cs.error : secondaryText,
    ),
  );

  return InputDecorationThemeData(
    filled: true,
    fillColor: GlassTokens.chipFill(cs),
    isDense: false,
    contentPadding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    border: outline(line),
    enabledBorder: outline(line),
    disabledBorder: outline(line.withValues(alpha: line.a / 2)),
    focusedBorder: outline(cs.primary.withValues(alpha: 0.5), width: 1.5),
    errorBorder: outline(cs.error),
    focusedErrorBorder: outline(cs.error, width: 1.5),
    hintStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.55)),
    labelStyle: labelStyle,
    floatingLabelStyle: labelStyle,
    // The default counter colour measured ~2.1:1 on the light glass. Colour
    // only: the size stays the theme's helper (bodySmall) size.
    counterStyle: TextStyle(color: secondaryText),
  );
}
