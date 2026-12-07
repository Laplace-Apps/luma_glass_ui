import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_glass_ui/luma_glass_ui.dart';

void main() {
  final theme = LumaGlassTheme.apply(ThemeData.light());

  test('Material modal backgrounds are solid surfaces', () {
    expect(theme.dialogTheme.backgroundColor, theme.colorScheme.surface);
    expect(theme.bottomSheetTheme.backgroundColor, theme.colorScheme.surface);
  });

  testWidgets('opaque dialog keeps its copy on a solid modal surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showGlassDialog<void>(
                context,
                barrierColor: Colors.black.withValues(alpha: 0.38),
                builder: (dialogContext) => const GlassDialog.opaque(
                  title: 'Delete profile?',
                  child: Text('This cannot be undone.'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('This cannot be undone.'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(GlassSurface), findsOneWidget);
  });

  testWidgets('solid sheet works with plain search content', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showGlassSheet<void>(
                context,
                solidSurface: true,
                builder: (_) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: TextField(
                    decoration: InputDecoration(hintText: 'City'),
                  ),
                ),
              ),
              child: const Text('Search'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.widget<BottomSheet>(find.byType(BottomSheet)).backgroundColor,
      theme.colorScheme.surface,
    );
  });

  testWidgets('opaque GlassSheet does not blur the barrier', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showGlassSheet<void>(
                context,
                builder: (_) => const GlassSheet.opaque(
                  title: 'Choose a city',
                  child: Text('London'),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('London'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });
}
