// A place whose icon has a badge says what the badge counts; it still draws its
// name alone.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

const _places = [
  PolariscopeDestination(
    icon: PolariscopeBadge(label: '3', child: Text('◇')),
    label: 'Today',
    semanticLabel: 'Today, 3 questions',
  ),
  PolariscopeDestination(icon: Text('▢'), label: 'Tasks'),
];

void main() {
  final shells = {
    'bar': PolariscopeNavigationBar(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: (_) {},
    ),
    'rail': PolariscopeNavigationRail(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: (_) {},
    ),
    'scaffold': PolariscopeScaffold(
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: (_) {},
      body: const SizedBox.expand(),
    ),
  };
  for (final MapEntry(key: name, value: shell) in shells.entries) {
    testWidgets('$name: a badge on a place is heard', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(PolariscopeApp(home: shell));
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
