import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_glass_ui/luma_glass_ui.dart';

void main() {
  testWidgets('high contrast replaces blur with an opaque surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(highContrast: true),
          child: Scaffold(
            body: SizedBox(
              width: 200,
              height: 100,
              child: GlassSurface.floating(
                borderRadius: BorderRadius.circular(20),
                child: const Center(child: Text('Glass')),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Glass'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('button and navigation dock report interaction', (tester) async {
    var pressed = 0;
    var selected = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              GlassButton(label: 'Continue', onPressed: () => pressed++),
              GlassNavigationDock(
                destinations: const [
                  GlassDestination(icon: Icons.home, label: 'Home'),
                  GlassDestination(icon: Icons.settings, label: 'Settings'),
                ],
                selectedIndex: 0,
                onSelected: (index) => selected = index,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Continue'));
    await tester.tap(find.byIcon(Icons.settings));
    expect(pressed, 1);
    expect(selected, 1);
  });

  testWidgets('glass form controls report changed values', (tester) async {
    var checked = false;
    var switched = true;
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              GlassCheckbox(
                label: 'Check me',
                value: false,
                onChanged: (v) => checked = v,
              ),
              GlassSwitch(
                label: 'Switch me',
                value: true,
                onChanged: (v) => switched = v,
              ),
              GlassSegmentedControl<int>(
                segments: const [
                  GlassSegment(value: 0, label: 'First'),
                  GlassSegment(value: 1, label: 'Second'),
                ],
                value: 0,
                onChanged: (v) => selected = v,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Check me'));
    await tester.tap(find.text('Switch me'));
    await tester.tap(find.text('Second'));
    expect(checked, isTrue);
    expect(switched, isFalse);
    expect(selected, 1);
  });

  testWidgets('glass select opens a menu and returns the chosen value', (
    tester,
  ) async {
    var chosen = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: GlassSelect<int>(
              value: 0,
              options: const [
                GlassOption(
                  value: 0,
                  label: 'Aurora',
                  icon: Icons.auto_awesome,
                ),
                GlassOption(value: 1, label: 'Ocean', icon: Icons.water),
              ],
              onChanged: (value) => chosen = value,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Aurora'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ocean'));
    await tester.pumpAndSettle();
    expect(chosen, 1);
  });
}
