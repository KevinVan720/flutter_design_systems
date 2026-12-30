import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// What was said last stands as far over the field in every frame in which the keyboard comes and goes.
void main() {
  setUpAll(loadFaces);

  for (final (name, size) in const [('phone', Size(402, 874)), ('tablet', Size(1024, 1366))]) {
    testWidgets('A chat and its field go with the keyboard together, on a $name', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 62, bottom: 34)
        ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=chat&id=quill'));
      await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      double between() {
        final field = tester.getRect(find.byType(GlassComposer).last);
        final said = find.byType(GlassChatBubble).evaluate().map((e) => tester.getRect(find.byWidget(e.widget)).bottom).reduce((a, b) => a > b ? a : b);
        return field.top - said;
      }

      double field() => size.height - tester.getRect(find.byType(GlassComposer).last).bottom;
      final rest = between(), foot = field();
      for (final high in const <double>[4, 20, 60, 120, 200, 280, 328, 328, 300, 220, 120, 40, 0, 0]) {
        tester.view
          ..viewInsets = FakeViewPadding(bottom: high)
          ..padding = FakeViewPadding(top: 62, bottom: high > 34 ? 0 : 34 - high);
        await tester.pump(const Duration(milliseconds: 16));
        expect(between(), moreOrLessEquals(rest, epsilon: .5), reason: 'the keyboard $high high');
        expect(field(), greaterThanOrEqualTo(foot), reason: 'the field dips, the keyboard $high high');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  for (final (page, act) in const [('detail', null), ('tasks', 'New task')]) {
    testWidgets('What scrolls is drawn on under the keyboard, $page', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 780)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page'));
      await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
      Future<void> wait() async {
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      await wait();
      if (act != null) {
        await tester.tap(find.bySemanticsLabel(act).last);
        await wait();
      }
      await tester.tapAt(tester.getTopLeft(find.byType(EditableText).last) + const Offset(20, 8));
      tester.view.viewInsets = const FakeViewPadding(bottom: 330);
      await wait();
      final scroll = find.ancestor(of: find.byType(EditableText).last, matching: find.byType(SingleChildScrollView)).last;
      final box = tester.getRect(scroll);
      expect(box.bottom, moreOrLessEquals(450, epsilon: 5), reason: 'it ends at the keyboard, so that a field is brought over it');
      final clip = tester.renderObject<RenderClipRect>(find.ancestor(of: scroll, matching: find.byType(ClipRect)).first);
      expect(clip.clipper!.getClip(box.size).bottom + box.top, greaterThanOrEqualTo(780));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
