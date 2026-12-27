import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

// A pill has no words for its name: a screen reader heard only the choice.
void main() {
  testWidgets('a select pill is heard by its name and its choice', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var shown = 'Light';
    await tester.pumpWidget(
      NothingApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, set) => NothingSelect<String>.pill(
              semanticLabel: 'Theme',
              value: shown,
              items: const [
                NothingSelectItem(value: 'Light', label: 'Light'),
                NothingSelectItem(value: 'Dark', label: 'Dark'),
              ],
              onChanged: (next) => set(() => shown = next),
            ),
          ),
        ),
      ),
    );
    final pill = find.bySemanticsLabel('Theme');
    expect(
      tester.getSemantics(pill),
      matchesSemantics(
        label: 'Theme',
        value: 'Light',
        isButton: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
        hasExpandedState: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(pill);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(pill).value, 'Dark');
    semantics.dispose();
  });
}
