import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'support/stint.dart';

/// A new task that is saved from Search goes with its sheet as it was written.
void main() {
  setUpAll(loadFaces);

  for (final width in [402.0, 1440.0]) {
    testWidgets('A new task saved from Search goes as it was written, at $width', (tester) async {
      tester.view
        ..physicalSize = Size(width, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=tasks'));
      final kept = launch.createRepository()..latency = Duration.zero;
      await tester.pumpWidget(stintPlain(launch, kept));
      Future<void> wait() async {
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      await wait();
      final before = kept.snapshot.tasks.length;
      final host = tester.widget<StudioScope>(find.byType(StudioScope).first).host.currentState!;
      host.create();
      await wait();
      final page = find.byType(TaskPage);
      await tester.enterText(find.descendant(of: page, matching: find.byType(EditableText)).first, 'Hang the guide proofs');
      await tester.pump();
      host.save();
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 30));
        expect(find.descendant(of: page, matching: find.byType(UnderViews)), findsNothing);
      }
      await wait();
      expect(page, findsNothing);
      expect(kept.snapshot.tasks, hasLength(before + 1));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
