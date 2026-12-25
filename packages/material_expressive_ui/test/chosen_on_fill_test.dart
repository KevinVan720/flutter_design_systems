// Where an app fills the chosen row or the chosen destination's indicator, the radio and the icon on it can take a colour of
// their own: ExpressiveThemeData.radioRowTheme and a destination's iconColor. With neither set they are drawn as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_ui/material_ui.dart';

WidgetStateProperty<Color?> _chosen(Color color) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? color : null,
    );

Future<void> _pump(
  WidgetTester tester,
  ExpressiveThemeData theme,
  Widget child,
) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => ExpressiveHost(
        theme: theme,
        brightness: Brightness.light,
        child: app!,
      ),
      home: Material(child: child),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final base = ExpressiveThemeData.baseline(Brightness.light);
  const ink = Color(0xFFFFFFFF);

  testWidgets('radioRowTheme colours a row\'s radio and not one alone', (
    tester,
  ) async {
    final row = ExpressiveRadioRow(
      label: const Text('Pickup'),
      selected: true,
      onPressed: () {},
    );
    final alone = ExpressiveRadio(selected: true, onPressed: () {});
    Finder ring(Type type) => find.descendant(
      of: find.byType(type),
      matching: find.byWidgetPredicate(
        (w) =>
            w is CustomPaint && '${w.painter.runtimeType}' == '_RadioPainter',
      ),
    );
    for (final (theme, inRow) in [
      (base, base.colors.primary),
      (
        base.copyWith(
          radioRowTheme: ExpressiveComponentThemeData(
            foregroundColor: _chosen(ink),
          ),
        ),
        ink,
      ),
    ]) {
      await _pump(tester, theme, row);
      expect(
        ring(ExpressiveRadioRow),
        paints
          ..circle()
          ..circle(color: inRow, style: PaintingStyle.stroke),
      );
      await _pump(tester, theme, alone);
      expect(
        ring(ExpressiveRadio),
        paints
          ..circle()
          ..circle(color: base.colors.primary, style: PaintingStyle.stroke),
      );
    }
  });

  testWidgets('a destination\'s iconColor colours its icon, not its label', (
    tester,
  ) async {
    Color? colorOf(Finder at) => tester
        .widget<RichText>(
          find.descendant(of: at, matching: find.byType(RichText)),
        )
        .text
        .style!
        .color;
    final seen = <Color?>[];
    for (final theme in [
      base,
      base.copyWith(
        navigationItemTheme: ExpressiveComponentThemeData(
          iconColor: _chosen(ink),
        ),
      ),
    ]) {
      await _pump(
        tester,
        theme,
        ExpressiveNavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: const [
            ExpressiveNavItem(Icon(Icons.home), Text('Home')),
            ExpressiveNavItem(Icon(Icons.search), Text('Search')),
          ],
        ),
      );
      seen
        ..add(colorOf(find.byIcon(Icons.home)))
        ..add(colorOf(find.text('Home')))
        ..add(colorOf(find.byIcon(Icons.search)));
    }
    expect(seen[0], isNot(ink));
    expect(seen[3], ink);
    expect(seen[4], seen[1], reason: 'the label stays');
    expect(seen[5], seen[2], reason: 'another destination stays');
  });
}
