// The action of a toast stands on the line of its message, and in the middle of
// several.
import 'dart:convert';

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The action's typeface has its capitals elsewhere in a line than the words'.
  setUpAll(() async {
    final families =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final family in families.cast<Map<String, Object?>>()) {
      final loader = FontLoader(family['family']! as String);
      for (final font
          in (family['fonts']! as List).cast<Map<String, Object?>>()) {
        loader.addFont(rootBundle.load(font['asset']! as String));
      }
      await loader.load();
    }
  });

  RenderParagraph wordsOf(WidgetTester tester, String words) =>
      tester.renderObject(
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is RichText &&
                  widget.text.toPlainText().toLowerCase() ==
                      words.toLowerCase(),
            )
            .last,
      );

  Rect rectOf(WidgetTester tester, String words) {
    final text = wordsOf(tester, words);
    return MatrixUtils.transformRect(
      text.getTransformTo(null),
      Offset.zero & text.size,
    );
  }

  double lineOf(WidgetTester tester, String words) {
    final text = wordsOf(tester, words);
    return MatrixUtils.transformPoint(
      text.getTransformTo(null),
      Offset(
        0,
        text.getDryBaseline(text.constraints, TextBaseline.alphabetic)!,
      ),
    ).dy;
  }

  Future<void> show(
    WidgetTester tester,
    double width,
    String message, [
    String? title,
  ]) async {
    tester.view
      ..physicalSize = Size(width, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const page = ValueKey('page');
    await tester.pumpWidget(const ComicApp(home: SizedBox.expand(key: page)));
    await tester.pump();
    showComicSnackBar(
      tester.element(find.byKey(page)),
      message,
      title: title,
      tone: ComicTone.info,
      actionLabel: 'Undo',
      onAction: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  const long = 'The new names stay in the plan of the guide and in its notes';
  testWidgets('the action stands on the line of the message', (tester) async {
    await show(tester, 1200, 'Kept');
    expect(lineOf(tester, 'Undo'), closeTo(lineOf(tester, 'Kept'), .5));
    await close(tester);
  });

  testWidgets('the action and the mark stand in the middle of several lines', (
    tester,
  ) async {
    await show(tester, 1200, long);
    final words = rectOf(tester, long);
    expect(words.height, greaterThan(30), reason: 'several lines');
    expect(rectOf(tester, 'Undo').center.dy, closeTo(words.center.dy, 2));
    expect(
      tester.getCenter(find.byType(ComicToneMark)).dy,
      closeTo(words.center.dy, .5),
    );
    await close(tester);
  });

  testWidgets('a toast has a title and an action', (tester) async {
    await show(tester, 402, long, 'Kept');
    expect(
      rectOf(tester, 'Undo').top,
      greaterThan(rectOf(tester, long).bottom),
    );
    await close(tester);
  });
}
