import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_glass_ui_gallery/main.dart';

void main() {
  for (final size in [
    const Size(390, 844),
    const Size(1000, 550),
    const Size(1280, 800),
  ]) {
    testWidgets('gallery lays out at ${size.width.toInt()} px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const GalleryApp());
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Glass, with room to breathe.'), findsOneWidget);
      expect(find.byType(SegmentedButton), findsNothing);
      expect(find.byType(DropdownButton), findsNothing);
      expect(find.byType(PopupMenuButton), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('appearance control updates the gallery theme', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GalleryApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Dark'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!.brightness,
      Brightness.dark,
    );
  });

  testWidgets('date picker opens on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GalleryApp());
    final trigger = find.text('Choose date');
    await tester.ensureVisible(trigger);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(trigger);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CalendarDatePicker), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
