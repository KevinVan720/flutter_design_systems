import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() {
  for (final (width, middle, says) in [
    (834.0, 417.0, 'whose list is away'),
    (1440.0, 856.0, 'beside its list'),
  ]) {
    testWidgets('a toast stands in the middle of a page $says', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);
      late BuildContext page;
      await tester.pumpWidget(
        HyperApp(
          home: HyperScaffold(
            destinations: const [
              HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
              HyperDestination(
                icon: HyperIcon(HyperIcons.search),
                label: 'Find',
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      showHyperToast(
        page,
        const Text('Saved'),
        actionLabel: const Text('Undo'),
        onAction: () {},
      );
      await tester.pumpAndSettle();
      final words = tester.getRect(find.text('Saved'));
      final action = tester.getRect(find.text('Undo'));
      expect(
        (words.left + action.right) / 2,
        moreOrLessEquals(middle, epsilon: 8),
      );
      // The action is one of the words.
      double size(String text) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .fontSize!;
      expect(size('Undo'), size('Saved'));
    });
  }
}
