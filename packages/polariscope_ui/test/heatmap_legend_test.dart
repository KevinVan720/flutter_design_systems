// A heatmap's key: its scale's steps with the least and the greatest value at
// their ends, silent for a screen reader, and gone when it is not wanted.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

void main() {
  setUpAll(polariscopeLoadFonts);

  Widget chart({
    bool legend = true,
    double? max,
    List<List<double?>> values = const [
      [12, 40, null, 31],
      [25, 87, 54, 18],
      [33, 61, 70, 22],
    ],
    double width = 420,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
  }) => PolariscopeApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: PolariscopeHeatmap(
                values: values,
                rowLabels: const ['Mon', 'Tue', 'Wed'],
                columnLabels: const ['9', '10', '11', '14'],
                semanticLabel: 'Focus time',
                max: max,
                showLegend: legend,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('the least stands before the greatest, both silent', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(chart());
    await tester.pumpAndSettle();
    final least = tester.getRect(find.text('12'));
    final most = tester.getRect(find.text('87'));
    expect(least.right, lessThan(most.left));
    expect(least.center.dy, moreOrLessEquals(most.center.dy, epsilon: 0.5));
    expect(find.bySemanticsLabel('12'), findsNothing);
    expect(find.bySemanticsLabel('87'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a scale of the app\'s own', (tester) async {
    await tester.pumpWidget(chart(max: 100));
    await tester.pumpAndSettle();
    expect(find.text('100'), findsOneWidget);
    expect(find.text('87'), findsNothing);
  });

  testWidgets('no key when it is not wanted, or without a value', (
    tester,
  ) async {
    await tester.pumpWidget(chart(legend: false));
    await tester.pumpAndSettle();
    expect(find.text('87'), findsNothing);
    await tester.pumpWidget(
      chart(
        values: const [
          [null, null, null, null],
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('its words grow with the text once', (tester) async {
    await tester.pumpWidget(chart());
    await tester.pumpAndSettle();
    final plain = tester.getSize(find.text('87')).height;
    await tester.pumpWidget(chart(textScale: 2));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text('87')).height, lessThan(plain * 2.2));
  });

  for (final direction in TextDirection.values) {
    testWidgets('on a phone at 200 %, ${direction.name}', (tester) async {
      await tester.pumpWidget(
        chart(width: 320, textScale: 2, direction: direction),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final least = tester.getRect(find.text('12'));
      final most = tester.getRect(find.text('87'));
      expect(least.center.dx < most.center.dx, direction == TextDirection.ltr);
    });
  }
}
