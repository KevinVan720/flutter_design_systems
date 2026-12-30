import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/shader_pixels.dart';

// A box filled with a gradient, the shader a test can have without a program.
Widget _box(double width, double height) => SizedBox(
  width: width,
  height: height,
  child: const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(colors: [Color(0xFF000000), Color(0xFFFFFFFF)]),
    ),
  ),
);

void main() {
  double screens(WidgetTester tester) =>
      shaderScreens(tester, counts: (shader) => shader is ui.Gradient);

  // A window of 800 by 600.
  Future<void> show(WidgetTester tester, List<Widget> boxes) => tester
      .pumpWidget(Stack(textDirection: TextDirection.ltr, children: boxes));

  testWidgets('a layer that covers the window is one, a second is two', (
    tester,
  ) async {
    await show(tester, [_box(800, 600)]);
    expect(screens(tester), 1);
    await show(tester, [_box(800, 600), _box(400, 600)]);
    expect(screens(tester), 1.5);
  });

  testWidgets('what a clip or the window cuts off is not counted', (
    tester,
  ) async {
    await show(tester, [
      Positioned(left: 600, child: _box(400, 600)),
      Positioned(
        width: 200,
        height: 600,
        child: ClipRect(
          child: OverflowBox(
            maxWidth: 800,
            alignment: Alignment.topLeft,
            child: _box(800, 600),
          ),
        ),
      ),
    ]);
    expect(screens(tester), 0.5);
  });

  testWidgets('a scaled box counts at the size it is shown', (tester) async {
    await show(tester, [
      Positioned(
        left: 200,
        top: 100,
        child: Transform.scale(
          scale: 0.5,
          alignment: Alignment.topLeft,
          child: _box(400, 300),
        ),
      ),
    ]);
    expect(screens(tester), closeTo(200 * 150 / (800 * 600), 1e-9));
  });

  testWidgets('only programs count unless asked', (tester) async {
    await show(tester, [_box(800, 600)]);
    expect(shaderScreens(tester), 0);
  });
}
