// RawWholeInView: a page that scrolls to the caret shows all that is round it,
// too, and one lower than that goes by the caret.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _button = Key('button'), _over = Key('over');

void main() {
  late TextEditingController text;
  late ScrollController page;
  setUp(() {
    text = TextEditingController();
    page = ScrollController();
    addTearDown(text.dispose);
    addTearDown(page.dispose);
  });

  Future<void> pump(
    WidgetTester tester, {
    double height = 400,
    double before = 320,
    double? margin = 8,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(400, height);
    addTearDown(tester.view.reset);
    final field = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(key: _over, height: 30),
        RawTextField(
          controller: text,
          maxLines: null,
          style: const TextStyle(fontSize: 20, height: 1),
        ),
        const SizedBox(key: _button, height: 60),
      ],
    );
    await tester.pumpWidget(
      harness(
        SingleChildScrollView(
          controller: page,
          child: Column(
            children: [
              SizedBox(height: before),
              if (margin == null)
                field
              else
                RawWholeInView(margin: margin, child: field),
              const SizedBox(height: 600),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> write(WidgetTester tester, int lines) async {
    await tester.enterText(
      find.byType(RawTextField),
      List.filled(lines, 'line').join('\n'),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('what stands under the words comes into view with them', (
    tester,
  ) async {
    await pump(tester);
    for (var lines = 1; lines <= 6; lines++) {
      await write(tester, lines);
      expect(tester.getRect(find.byKey(_button)).bottom, 392, reason: '$lines');
    }
  });

  testWidgets('without it the page goes by the caret alone', (tester) async {
    await pump(tester, margin: null);
    await write(tester, 6);
    expect(tester.getRect(find.byKey(_button)).bottom, greaterThan(400));
  });

  testWidgets('what stands over the words, too', (tester) async {
    await pump(tester);
    page.jumpTo(345);
    await tester.pump();
    await write(tester, 1);
    expect(tester.getRect(find.byKey(_over)).top, 8);
  });

  testWidgets('its margin is the app\'s', (tester) async {
    await pump(tester, margin: 20);
    await write(tester, 3);
    expect(tester.getRect(find.byKey(_button)).bottom, 380);
    await pump(tester, margin: 0);
    await write(tester, 4);
    expect(tester.getRect(find.byKey(_button)).bottom, 400);
  });

  testWidgets('one whole in view leaves the page where it is', (tester) async {
    await pump(tester, before: 100);
    await write(tester, 3);
    expect(page.offset, 0);
  });

  testWidgets('a page lower than it goes by the caret', (tester) async {
    await pump(tester, height: 120, before: 100);
    await write(tester, 6);
    final words = tester.getRect(find.byType(EditableText));
    expect(words.bottom, inInclusiveRange(20, 120));
  });
}
