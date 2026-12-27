// What an app can change: for all of it, for one kind of part, for one part.
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTypeface;

import 'support.dart';

const _red = Color(0xFFD71921);

NothingFace _face(WidgetTester tester, Finder of) => tester
    .widget<NothingSurface>(
      find.descendant(of: of, matching: find.byType(NothingSurface)).first,
    )
    .face;

void _none() {}

void main() {
  for (final (name, make) in [
    ('light', NothingThemeData.light),
    ('dark', NothingThemeData.dark),
  ]) {
    group('A $name theme', () {
      test('takes the accent it is given', () {
        expect(make(accent: _red).colors.accent, _red);
        expect(make(accent: _red).colors.page, make().colors.page);
      });

      test('sets its titles in the slab face or in the typeface', () {
        final slab = make().textTheme,
            plain = make(titles: NothingTitles.plain).textTheme;
        expect(slab.display.fontFamily, isNot(slab.body.fontFamily));
        expect(plain.display.fontFamily, plain.body.fontFamily);
        expect(plain.headline.fontFamily, plain.body.fontFamily);
      });

      test('sets its figures in dots or in the typeface', () {
        final dots = make().textTheme,
            plain = make(figures: NothingFigures.plain).textTheme;
        expect(dots.figure.fontFamily, isNot(dots.body.fontFamily));
        expect(plain.figure.fontFamily, plain.body.fontFamily);
      });

      test("takes the app's own typeface", () {
        final type = make(typeface: const RawTypeface(family: 'Inter'))
            .textTheme;
        expect(type.body.fontFamily, 'Inter');
        expect(type.label.fontFamily, 'Inter');
        expect(type.body.fontVariations, isNull);
      });
    });
  }

  testWidgets('the accent is on what goes on now', (tester) async {
    await show(
      tester,
      const NothingBadge(label: '3', active: true),
      theme: NothingThemeData.dark(accent: _red),
    );
    expect(_face(tester, find.byType(NothingBadge)).fill, _red);
  });

  testWidgets('corners: the app, one kind of part, one part', (tester) async {
    const card = NothingCard(child: Text('Studio'));
    double corner() {
      final face = _face(tester, find.byType(NothingCard));
      return face.corners?.topLeft.x ?? face.radius;
    }

    await show(
      tester,
      card,
      theme: NothingThemeData.dark(corners: const NothingCorners.all(4)),
    );
    expect(corner(), 4);
    final kind = NothingThemeData.dark(corners: const NothingCorners.all(4))
        .copyWith(
          cardStyle: NothingStyle.from(borderRadius: BorderRadius.circular(8)),
        );
    await show(tester, card, theme: kind);
    expect(corner(), 8);
    await show(
      tester,
      NothingCard(
        style: NothingStyle.from(borderRadius: BorderRadius.circular(30)),
        child: const Text('Studio'),
      ),
      theme: kind,
    );
    expect(corner(), 30);
  });

  testWidgets('density: close together, or roomy', (tester) async {
    Future<double> height(NothingDensity density) async {
      await show(
        tester,
        const NothingButton(onPressed: _none, child: Text('Save')),
        theme: NothingThemeData.dark(density: density),
      );
      return tester
          .getSize(
            find
                .descendant(
                  of: find.byType(NothingButton),
                  matching: find.byType(NothingSurface),
                )
                .first,
          )
          .height;
    }

    expect(
      await height(NothingDensity.compact),
      lessThan(await height(NothingDensity.comfortable)),
    );
  });
}
