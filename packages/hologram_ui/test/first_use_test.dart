// What an app on the web draws once, unseen, after its first picture stands, so
// that a first touch doesn't wait for it.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:hologram_ui/src/first_use.dart';

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('each piece is drawn too faint to be seen, and it ends', (
      tester,
    ) async {
      HologramFirstUse.isOn = true;
      addTearDown(() => HologramFirstUse.isOn = false);
      final boundary = GlobalKey();
      Future<Uint8List> seen() async => (await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final data = await image.toByteData();
        image.dispose();
        return data!.buffer.asUint8List();
      }))!;

      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: const HologramApp(home: Center(child: Text('Today'))),
        ),
      );
      final page = await seen();
      final over = find.descendant(
        of: find.byType(HologramFirstUse),
        matching: find.byType(ExcludeSemantics),
      );
      var frames = 0, began = false;
      for (; frames < 200; frames++) {
        await tester.pump(const Duration(milliseconds: 16));
        final draws = over.evaluate().isNotEmpty;
        if (began && !draws) break;
        began = began || draws;
        if (!draws) continue;
        final now = await seen();
        var apart = 0;
        for (var i = 0; i < page.length; i++) {
          final by = (now[i] - page[i]).abs();
          if (by > apart) apart = by;
        }
        expect(apart, lessThanOrEqualTo(4), reason: 'frame $frames');
      }
      expect(began, isTrue);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 16));
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    }, variant: TargetPlatformVariant.only(platform));
  }
}
