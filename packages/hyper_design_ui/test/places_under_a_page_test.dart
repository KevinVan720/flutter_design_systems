// Another place slides in on a phone. While a page is open over the places, or as
// one comes or goes, only that page moves.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

Future<List<double>> _to(
  WidgetTester tester, {
  required bool before,
  required bool after,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(402, 874);
  addTearDown(tester.view.reset);
  Widget app(int place, {required bool bar}) => HyperApp(
    debugShowCheckedModeBanner: false,
    home: HyperScaffold(
      showNavigation: bar,
      destinations: const [
        HyperDestination(icon: SizedBox.square(dimension: 9), label: 'Today'),
        HyperDestination(icon: SizedBox.square(dimension: 9), label: 'Tasks'),
      ],
      selectedIndex: place,
      onDestinationSelected: (_) {},
      body: Align(
        alignment: Alignment.topLeft,
        child: Text('Page $place', key: const Key('page')),
      ),
    ),
  );
  await tester.pumpWidget(app(0, bar: before));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpWidget(app(1, bar: after));
  final starts = <double>[];
  for (var frame = 0; frame < 30; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    starts.add(tester.getTopLeft(find.byKey(const Key('page'))).dx);
  }
  await tester.pump(const Duration(seconds: 1));
  return starts;
}

void main() {
  testWidgets('another place slides in', (tester) async {
    final starts = await _to(tester, before: true, after: true);
    expect(starts.first, greaterThan(300));
    expect(starts.last, lessThan(starts.first));
  });

  for (final (name, before, after) in [
    ('as a page opens over it', true, false),
    ('as the page over it goes', false, true),
    ('under an open page', false, false),
  ]) {
    testWidgets('a place stands where it is $name', (tester) async {
      final starts = await _to(tester, before: before, after: after);
      expect(starts.toSet(), hasLength(1));
      expect(starts.first, lessThan(30));
    });
  }
}
