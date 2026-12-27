// How dialogs, menus and tooltips come and go: Spectrum's times and curves.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

double _shown(WidgetTester tester, Finder of) => tester
    .widgetList<Opacity>(find.ancestor(of: of, matching: find.byType(Opacity)))
    .fold(1, (all, piece) => all * piece.opacity);

Future<BuildContext> _page(WidgetTester tester, {bool still = false}) async {
  late BuildContext page;
  await tester.pumpWidget(
    SpectrumApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: Builder(
        builder: (context) {
          page = context;
          return const SizedBox.expand();
        },
      ),
    ),
  );
  return page;
}

void main() {
  const dialog = SpectrumDialog(title: Text('Share'), content: Text('A link'));

  testWidgets('a dialog follows the darkening page and rises 20', (
    tester,
  ) async {
    final page = await _page(tester);
    showSpectrumDialog<void>(context: page, builder: (_) => dialog).ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(_shown(tester, find.text('Share')), 0);
    final low = tester.getTopLeft(find.text('Share')).dy;
    await tester.pump(const Duration(milliseconds: 135));
    expect(_shown(tester, find.text('Share')), inExclusiveRange(0.4, 0.65));
    await tester.pump(const Duration(milliseconds: 125));
    expect(_shown(tester, find.text('Share')), 1);
    expect(low - tester.getTopLeft(find.text('Share')).dy, closeTo(20, 0.01));
  });

  testWidgets('closed on its way in, a dialog leaves from there', (
    tester,
  ) async {
    final page = await _page(tester);
    showSpectrumDialog<void>(context: page, builder: (_) => dialog).ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 285));
    final shown = _shown(tester, find.text('Share'));
    final at = tester.getTopLeft(find.text('Share')).dy;
    Navigator.of(page).pop();
    await tester.pump();
    expect(_shown(tester, find.text('Share')), closeTo(shown, 0.001));
    expect(tester.getTopLeft(find.text('Share')).dy, closeTo(at, 0.01));
    await tester.pump(const Duration(milliseconds: 65));
    expect(_shown(tester, find.text('Share')), lessThan(shown));
    await tester.pump(const Duration(milliseconds: 66));
    await tester.pump();
    expect(find.text('Share'), findsNothing);
  });

  testWidgets('with less movement asked for, a dialog only fades', (
    tester,
  ) async {
    final page = await _page(tester, still: true);
    showSpectrumDialog<void>(context: page, builder: (_) => dialog).ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final at = tester.getTopLeft(find.text('Share')).dy;
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Share')).dy, at);
  });

  testWidgets('a menu eases in within a fifth of a second', (tester) async {
    await tester.pumpWidget(
      SpectrumApp(
        home: Center(
          child: SpectrumPicker<String>(
            labelText: 'Stage',
            value: null,
            items: const [
              SpectrumPickerItem(value: 'research', label: 'Research'),
              SpectrumPickerItem(value: 'design', label: 'Design'),
            ],
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SpectrumPicker<String>));
    await tester.pump();
    for (final (time, share) in [(50, 0.25), (100, 0.5), (150, 0.75)]) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        _shown(tester, find.text('Research')),
        closeTo(Curves.ease.transform(share), 0.02),
        reason: 'after $time ms',
      );
    }
    await tester.pump(const Duration(milliseconds: 50));
    expect(_shown(tester, find.text('Research')), closeTo(1, 0.01));

    // It leaves as fast, slowly at first.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    for (final share in [0.25, 0.5, 0.75]) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        _shown(tester, find.text('Research')),
        closeTo(1 - const Cubic(0.5, 0, 1, 1).transform(share), 0.02),
        reason: 'after ${200 * share} ms',
      );
    }
    await tester.pump(const Duration(milliseconds: 51));
    await tester.pump();
    expect(find.text('Research'), findsNothing);
  });

  testWidgets('a toast slides up from under its place in two fifths of a '
      'second, and down again', (tester) async {
    final page = await _page(tester);
    final toast = showSpectrumToast(page, const Text('Saved'));
    await tester.pump();
    double at() => tester.getTopLeft(find.text('Saved')).dy;
    final low = at();
    final seen = <double>[];
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      seen.add(at());
    }
    // Its own height and 12.
    final height = tester
        .getSize(
          find
              .ancestor(
                of: find.text('Saved'),
                matching: find.byType(SpectrumSurface),
              )
              .last,
        )
        .height;
    expect(low - seen.last, closeTo(height + 12, 0.5));
    double share(double y) => (low - y) / (low - seen.last);
    for (final (i, part) in [0.25, 0.5, 0.75].indexed) {
      expect(share(seen[i]), closeTo(Curves.ease.transform(part), 0.02));
    }

    toast.dismiss();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(share(at()), closeTo(1 - Curves.ease.transform(0.5), 0.02));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });
}
