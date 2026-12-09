import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_glass_ui/luma_glass_ui.dart';

void main() {
  test('standalone header stays lighter than a paired header in dark mode', () {
    final dark = ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
    );
    final paired = GlassTokens.appBarScrim(dark);
    final standalone = GlassTokens.standaloneAppBarScrim(dark);

    expect(paired.fillColor!.a, closeTo(0.72, 0.01));
    expect(standalone.fillColor!.a, closeTo(0.28, 0.01));
    expect(standalone.bottomEdge, paired.bottomEdge);
    expect(standalone.blur, paired.blur);
  });

  test('standalone and paired headers match in light mode', () {
    final light = ColorScheme.fromSeed(seedColor: Colors.blue);
    expect(
      GlassTokens.standaloneAppBarScrim(light).fillColor,
      GlassTokens.appBarScrim(light).fillColor,
    );
  });
}
