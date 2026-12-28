// On a wide window a page stands in the middle, its bar's title and keys and
// its footer on the same edges. It had stood at the window's start, with all
// the empty room at one side.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/plain_page.dart';

Future<void> _page(
  WidgetTester tester, {
  required double width,
  TextDirection direction = TextDirection.ltr,
  SketchPaper paper = SketchPaper.plain,
  AlignmentGeometry? alignment,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final theme = SketchThemeData.light().copyWith(paper: paper);
  const bar = SketchAppBar(
    title: SizedBox(key: ValueKey('title'), width: 80, height: 20),
    actions: [SketchTag(label: Text('Draft'))],
  );
  const body = SizedBox(
    key: ValueKey('body'),
    width: double.infinity,
    height: 40,
  );
  const foot = SizedBox(key: ValueKey('foot'), width: 80, height: 40);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: sketchPages,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => SketchHost(theme: theme, child: child!),
      home: Directionality(
        textDirection: direction,
        child: alignment == null
            ? const SketchScreen(
                maxWidth: 1200,
                topBar: bar,
                body: body,
                footer: foot,
              )
            : SketchScreen(
                maxWidth: 1200,
                alignment: alignment,
                topBar: bar,
                body: body,
                footer: foot,
              ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  Rect at(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(ValueKey(key)));

  for (final width in [1440.0, 1920.0, 2560.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('at ${width.round()}, ${direction.name}: in the middle, on '
          'one pair of edges', (tester) async {
        await _page(tester, width: width, direction: direction);
        final body = at(tester, 'body');
        expect(body.width, 1200);
        expect(body.center.dx, moreOrLessEquals(width / 2, epsilon: 0.5));
        final rtl = direction == TextDirection.rtl;
        final title = at(tester, 'title');
        final tag = tester.getRect(find.byType(SketchTag));
        final foot = at(tester, 'foot');
        expect(rtl ? title.right : title.left, rtl ? body.right : body.left);
        expect(rtl ? tag.left : tag.right, rtl ? body.left : body.right);
        expect(rtl ? foot.left : foot.right, rtl ? body.left : body.right);
      });
    }
  }

  testWidgets('on ruled paper its bar and its footer end where it does, and '
      'the margin line stands before it', (tester) async {
    await _page(
      tester,
      width: 1920,
      paper: const SketchPaper.ruled(gap: 32, margin: 72),
    );
    final body = at(tester, 'body');
    expect(body.width, 1200);
    expect(tester.getRect(find.byType(SketchTag)).right, body.right);
    expect(at(tester, 'foot').right, body.right);
    final lines = <double>[];
    expect(
      find.byType(SketchScreen),
      paints..everything((method, arguments) {
        // The rules run across, the margin line runs down.
        if (method == #drawLine) {
          final from = arguments[0] as Offset, to = arguments[1] as Offset;
          if (from.dx == to.dx) lines.add(from.dx);
        }
        return true;
      }),
    );
    expect(lines, [
      moreOrLessEquals(body.left - SketchSpacing.medium, epsilon: 1),
    ]);
  });

  testWidgets('at the start where its alignment says so', (tester) async {
    await _page(tester, width: 1920, alignment: AlignmentDirectional.topStart);
    expect(at(tester, 'body').left, SketchSpacing.pageMargin(1920));
    expect(at(tester, 'title').left, SketchSpacing.pageMargin(1920));
  });

  testWidgets('a phone has no room to share', (tester) async {
    await _page(tester, width: 402);
    expect(at(tester, 'body').left, SketchSpacing.pageMargin(402));
    expect(at(tester, 'body').right, 402 - SketchSpacing.pageMargin(402));
  });
}
