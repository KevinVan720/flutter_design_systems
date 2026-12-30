// On the web every shape goes through one program (see ink.dart), and a
// phone's chip pays for each of its pixels. A layer that shows at its edge
// alone, or is hidden by the next, is drawn round the edge alone.
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/material/ink.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/shader_pixels.dart';

void main() {
  tearDown(() => InkProgram.debugUse(null));

  Future<double> screens(WidgetTester tester, Widget page) async {
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(402 * 3, 780 * 3);
    addTearDown(tester.view.reset);
    InkProgram.debugUse(
      await tester.runAsync(
        () => ui.FragmentProgram.fromAsset('shaders/streamline.frag'),
      ),
    );
    await tester.pumpWidget(StreamlineApp(home: page));
    await tester.pump(const Duration(seconds: 1));
    return shaderScreens(tester);
  }

  testWidgets('a card as large as a phone goes through the program little more '
      'than once', (tester) async {
    expect(
      await screens(tester, const StreamlineCard(child: SizedBox.expand())),
      inInclusiveRange(0.9, 1.35),
    );
  });

  testWidgets('a page of cards and keys does so less than twice', (
    tester,
  ) async {
    expect(
      await screens(
        tester,
        ListView(
          children: [
            for (final task in ['Proof the map', 'Send the guide', 'Print'])
              StreamlineCard(
                child: Column(
                  children: [
                    SizedBox(height: 120, child: Text(task)),
                    StreamlineButton(onPressed: () {}, child: Text(task)),
                  ],
                ),
              ),
          ],
        ),
      ),
      lessThan(2),
    );
  });
}
