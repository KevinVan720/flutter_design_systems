// A place whose icon shows a count says it to a screen reader.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const places = [
    CarbonDestination(
      icon: Icon(CarbonIcons.home),
      label: 'Today',
      semanticLabel: 'Today, 3 wait for you',
    ),
    CarbonDestination(icon: Icon(CarbonIcons.book), label: 'Books'),
  ];
  for (final width in [402.0, 834.0, 1440.0]) {
    testWidgets('in a window $width wide', (tester) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CarbonApp(
          home: CarbonScaffold(
            destinations: places,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const SizedBox(),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(RegExp('^Today, 3 wait for you')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('^Books')), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      semantics.dispose();
    });
  }
}
