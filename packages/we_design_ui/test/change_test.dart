// What an app can change: for all of it, for one kind of part, for one part.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTypeface;

import 'support.dart';

const _blue = Color(0xFF0A7CFF);

WeFace _face(WidgetTester tester, Finder of) => tester
    .widget<WeSurface>(
      find.descendant(of: of, matching: find.byType(WeSurface)).first,
    )
    .face;

void _none() {}

void main() {
  for (final (name, make) in [
    ('light', WeThemeData.light),
    ('dark', WeThemeData.dark),
  ]) {
    group('A $name theme', () {
      test('takes the accent it is given', () {
        expect(make(accent: _blue).colors.accent, _blue);
        expect(make(accent: _blue).colors.page, make().colors.page);
      });

      test("takes the app's own typeface", () {
        final type = make(typeface: const RawTypeface(family: 'Inter'))
            .textTheme;
        for (final style in [type.figure, type.title, type.body, type.label]) {
          expect(style.fontFamily, 'Inter');
        }
      });

      test('has a care mode of its own', () {
        final care = make(care: true);
        expect(care.colors, isNot(make().colors));
        expect(care.textTheme.body.color, care.colors.ink);
      });
    });
  }

  testWidgets('a reader who asks for more contrast gets the care mode', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, const Text('Page'), theme: WeThemeData.light());
    expect(
      WeTheme.of(tester.element(find.text('Page'))).colors,
      WeColors.careLight,
    );
  });

  testWidgets('the accent is on the main button', (tester) async {
    await show(
      tester,
      const WeButton.primary(onPressed: _none, child: Text('Save')),
      theme: WeThemeData.dark(accent: _blue),
    );
    expect(_face(tester, find.byType(WeButton)).fill, _blue);
  });

  testWidgets('corners: the app, one kind of part, one part', (tester) async {
    const button = WeButton(onPressed: _none, child: Text('Studio'));
    double corner() {
      final face = _face(tester, find.byType(WeButton));
      return face.corners?.topLeft.x ?? face.radius;
    }

    const corners = WeCorners.all(4);
    await show(tester, button, theme: WeThemeData.dark(corners: corners));
    expect(corner(), 4);
    final kind = WeThemeData.dark(
      corners: corners,
      buttonStyle: WeStyle.from(borderRadius: BorderRadius.circular(12)),
    );
    await show(tester, button, theme: kind);
    expect(corner(), 12);
    await show(
      tester,
      WeButton(
        style: WeStyle.from(borderRadius: BorderRadius.circular(20)),
        onPressed: _none,
        child: const Text('Studio'),
      ),
      theme: kind,
    );
    expect(corner(), 20);
  });
}
