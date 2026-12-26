// A checkbox's and a radio's box is 24, its row (or 40 round a box alone) the target; the first line of the words stands
// on the box's middle at every size and text size; 40 is one line away.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'screens_matrix.dart' show loadScreenFonts;

void _drop(Object? _) {}

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  CivicThemeData? theme,
  double textScale = 1,
  double width = 1200,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      theme: theme ?? CivicThemeData.light(),
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: page!,
      ),
      home: Align(
        alignment: Alignment.topLeft,
        child: Padding(padding: const EdgeInsets.all(20), child: child),
      ),
    ),
  );
  // The app moves from one theme to the next.
  await tester.pumpAndSettle();
}

// The drawn box in [part].
Rect _box(WidgetTester tester, Finder part, double size) => tester.getRect(
  find
      .descendant(
        of: part,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.size == Size.square(size),
        ),
      )
      .first,
);

const _check = CivicCheckbox(value: true, onChanged: _drop, labelText: 'Email');

const _hinted = CivicCheckbox(
  value: true,
  onChanged: _drop,
  labelText: 'Text message',
  helperText: 'We send a text when your permit is ready.',
);

const _radios = CivicRadioGroup<String>(
  labelText: 'Vehicle',
  groupValue: 'car',
  onChanged: _drop,
  children: [
    CivicRadio(value: 'car', labelText: 'Car'),
    CivicRadioDivider(label: Text('or')),
    CivicRadio(value: 'none', labelText: 'None yet'),
  ],
);

void main() {
  setUpAll(loadScreenFonts);

  testWidgets('a box is 24 and its row 48', (tester) async {
    await _show(tester, _check);
    final row = tester.getRect(find.byType(CivicCheckbox));
    final box = _box(tester, find.byType(CivicCheckbox), 24);
    expect(row.height, 48);
    expect(box.left, row.left);
    expect(box.center.dy, moreOrLessEquals(row.center.dy, epsilon: .5));
    await _show(tester, _radios);
    final radio = find.byType(CivicRadio<String>).first;
    expect(tester.getRect(radio).height, 48);
    expect(_box(tester, radio, 24).left, tester.getRect(radio).left);
  });

  testWidgets("the first line stands on the box's middle", (tester) async {
    final big = CivicStyle.from(fixedSize: const Size.square(40));
    for (final width in [1200.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final (size, theme) in [
          (24.0, CivicThemeData.light()),
          (16.0, CivicThemeData.light().copyWith(density: RawDensity.compact)),
          (40.0, CivicThemeData.light().copyWith(checkboxStyle: big)),
        ]) {
          await _show(
            tester,
            _hinted,
            theme: theme,
            textScale: scale,
            width: width,
          );
          final words = tester.renderObject<RenderBox>(
            find.text('Text message'),
          );
          final line = TextPainter(
            text: TextSpan(
              text: 'T',
              style: tester.widget<Text>(find.text('Text message')).style,
            ),
            textDirection: TextDirection.ltr,
            textScaler: TextScaler.linear(scale),
          )..layout();
          expect(
            _box(tester, find.byType(CivicCheckbox), size).center.dy,
            moreOrLessEquals(
              words.localToGlobal(Offset.zero).dy + line.height / 2,
              epsilon: 1,
            ),
            reason: 'box $size, text $scale, window $width',
          );
          line.dispose();
        }
      }
    }
  });

  testWidgets('a box alone keeps the width a tap needs', (tester) async {
    await _show(
      tester,
      Semantics(
        label: 'Done',
        child: const CivicCheckbox(value: false, onChanged: _drop),
      ),
    );
    final target = tester.getRect(find.byType(CivicCheckbox));
    expect(target.width, 40);
    expect(target.height, 48);
    expect(_box(tester, find.byType(CivicCheckbox), 24).left, target.left);
  });

  testWidgets("a group's divider stands on the circles' middle", (
    tester,
  ) async {
    await _show(tester, _radios);
    expect(
      tester.getCenter(find.text('or')).dx,
      _box(tester, find.byType(CivicRadio<String>).first, 24).center.dx,
    );
  });

  testWidgets('40 is one line away, for the app and for one part', (
    tester,
  ) async {
    final big = CivicStyle.from(fixedSize: const Size.square(40));
    await _show(
      tester,
      _radios,
      theme: CivicThemeData.light().copyWith(radioStyle: big),
    );
    final radio = find.byType(CivicRadio<String>).first;
    final circle = _box(tester, radio, 40);
    expect(circle.size, const Size.square(40));
    expect(tester.getCenter(find.text('or')).dx, circle.center.dx);
    await _show(
      tester,
      CivicCheckbox(
        value: true,
        onChanged: _drop,
        labelText: 'Email',
        style: big,
      ),
    );
    expect(
      _box(tester, find.byType(CivicCheckbox), 40).size,
      const Size.square(40),
    );
  });
}
