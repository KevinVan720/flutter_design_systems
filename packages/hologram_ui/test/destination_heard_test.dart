// A place whose icon has a badge says what the badge counts; it still draws its
// name alone.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

const _places = [
  HologramDestination(
    icon: HologramBadge(label: '3', child: Text('◇')),
    label: 'Today',
    semanticLabel: 'Today, 3 questions',
  ),
  HologramDestination(icon: Text('▢'), label: 'Tasks'),
];

void main() {
  final shells = {
    'bar': HologramNavigationBar(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: (_) {},
    ),
    'rail': HologramNavigationRail(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: (_) {},
    ),
    'scaffold': HologramScaffold(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: (_) {},
      body: const SizedBox.expand(),
    ),
  };
  for (final MapEntry(key: name, value: shell) in shells.entries) {
    testWidgets('$name: a badge on a place is heard', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(HologramApp(home: shell));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp('^Today, 3 questions')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('^Tasks')), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      semantics.dispose();
    });
  }
}
