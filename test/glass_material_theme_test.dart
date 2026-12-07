import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_glass_ui/luma_glass_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('Material theme uses Luma fills in $brightness', () {
      final base = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: brightness,
        ),
      );
      final glass = LumaGlassTheme.apply(base);
      final fill = GlassTokens.chipFill(base.colorScheme);

      expect(glass.cardTheme.color, fill);
      expect(glass.inputDecorationTheme.fillColor, fill);
      expect(glass.iconButtonTheme.style?.backgroundColor?.resolve({}), fill);
      expect(glass.listTileTheme.tileColor, Colors.transparent);
      expect(glass.dialogTheme.backgroundColor, base.colorScheme.surface);
      expect(glass.bottomSheetTheme.backgroundColor, base.colorScheme.surface);
      expect(
        glass.textButtonTheme.style?.backgroundColor?.resolve({}),
        Colors.transparent,
      );
      expect(glass.textButtonTheme.style?.side?.resolve({}), BorderSide.none);
      expect(
        glass.filledButtonTheme.style?.minimumSize?.resolve({}),
        const Size(44, 44),
      );
      expect(glass.colorScheme, base.colorScheme);
    });
  }
}
