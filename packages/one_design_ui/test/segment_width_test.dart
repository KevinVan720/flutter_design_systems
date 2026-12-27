import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

// The word of the chosen segment is bold, and wider: the whole control grew and
// shrank with the choice.
void main() {
  testWidgets('segments keep their width as the choice changes', (
    tester,
  ) async {
    var value = 'Projects';
    await tester.pumpWidget(
      OneApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, set) => OneSegmentedButton<String>(
              value: value,
              onChanged: (next) => set(() => value = next),
              segments: const [
                OneSegment(value: 'Projects', label: 'Projects'),
                OneSegment(value: 'Team', label: 'Team'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final whole = tester.getRect(find.byType(OneSegmentedButton<String>));
    final word = tester.getCenter(find.text('Projects'));
    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();
    expect(value, 'Team');
    expect(tester.getRect(find.byType(OneSegmentedButton<String>)), whole);
    expect(tester.getCenter(find.text('Projects')), word);
  });
}
