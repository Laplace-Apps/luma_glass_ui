import 'package:flutter/material.dart';

import 'glass_input_decoration.dart';
import 'glass_tokens.dart';

/// Applies Luma's translucent visual language to Flutter's built-in controls.
///
/// Explicit [GlassSurface] widgets are still used where backdrop blur is
/// needed. Material themes can style fills and borders, but cannot insert a
/// backdrop filter into an arbitrary widget's render tree.
abstract final class LumaGlassTheme {
  static ThemeData apply(ThemeData base) {
    final cs = base.colorScheme;
    final fill = GlassTokens.chipFill(cs);
    final line = GlassTokens.chipLine(cs);
    final radius = BorderRadius.circular(16);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: line),
    );
    ButtonStyle button({bool emphasized = false}) => ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return fill.withValues(alpha: 0.5);
        }
        return emphasized
            ? Color.alphaBlend(cs.primary.withValues(alpha: 0.16), fill)
            : fill;
      }),
      foregroundColor: WidgetStatePropertyAll(
        emphasized ? cs.primary : cs.onSurface,
      ),
      side: WidgetStatePropertyAll(BorderSide(color: line)),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      shape: WidgetStatePropertyAll(shape),
    );

    return base.copyWith(
      inputDecorationTheme: glassInputDecorationTheme(
        cs,
        secondaryText: cs.onSurface.withValues(alpha: 0.65),
      ),
      cardTheme: CardThemeData(
        color: fill,
        elevation: 0,
        shape: shape,
        clipBehavior: Clip.antiAlias,
      ),
      // A list tile often sits *inside* a glass sheet or card. Its parent
      // owns the surface; painting another fill here creates nested panels.
      listTileTheme: base.listTileTheme.copyWith(tileColor: Colors.transparent),
      filledButtonTheme: FilledButtonThemeData(style: button(emphasized: true)),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: button(emphasized: true),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(style: button()),
      // TextButton is the quiet action in dialogs and sheets (Cancel, Clear,
      // links). Keep it as text; use OutlinedButton for a glass capsule.
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(cs.primary),
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          side: const WidgetStatePropertyAll(BorderSide.none),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(fill),
          side: WidgetStatePropertyAll(BorderSide(color: line)),
          shape: WidgetStatePropertyAll(shape),
          minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
        ),
      ),
      floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
        backgroundColor: fill,
        foregroundColor: cs.primary,
        elevation: 0,
        shape: shape,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: fill,
        selectedColor: Color.alphaBlend(
          cs.primary.withValues(alpha: 0.18),
          fill,
        ),
        side: BorderSide(color: line),
        shape: shape,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? cs.primary : fill,
        ),
        side: BorderSide(color: line, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? cs.primary
              : cs.onSurface.withValues(alpha: 0.7),
        ),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: cs.primary,
        inactiveTrackColor: fill,
        thumbColor: cs.primary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: cs.primary,
        linearTrackColor: fill,
        circularTrackColor: fill,
      ),
      expansionTileTheme: base.expansionTileTheme.copyWith(
        backgroundColor: fill,
        collapsedBackgroundColor: fill,
        shape: shape,
        collapsedShape: shape,
      ),
      dialogTheme: base.dialogTheme.copyWith(
        // Material dialogs have their own dim barrier. A translucent chip
        // fill behind reading content loses contrast against that barrier.
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: fill,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: fill,
        contentTextStyle: TextStyle(color: cs.onSurface),
        shape: shape,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: ShapeDecoration(color: fill, shape: shape),
        textStyle: TextStyle(color: cs.onSurface),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(fill),
          shape: WidgetStatePropertyAll(shape),
        ),
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: fill,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      bottomAppBarTheme: base.bottomAppBarTheme.copyWith(
        color: fill,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: fill,
        elevation: 0,
        indicatorColor: cs.primary.withValues(alpha: 0.18),
      ),
      navigationRailTheme: base.navigationRailTheme.copyWith(
        backgroundColor: fill,
        indicatorColor: cs.primary.withValues(alpha: 0.18),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1),
    );
  }
}
