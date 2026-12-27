import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A dialog's own words stand in the middle, and those of the fields in it stood
// there too: a hint in the middle, and what was typed at the edge.
void main() {
  testWidgets('the words of a field on a dialog begin at its edge', (
    tester,
  ) async {
    await tester.pumpWidget(
      HyperApp(
        home: HyperDialog(
          title: const Text('New project'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Some words'),
              const HyperTextField(labelText: 'Name', hintText: 'River walk'),
              const HyperTextField(hintText: 'Notes', maxLines: 3),
              HyperSelect<int>(
                labelText: 'Client',
                hintText: 'Choose',
                items: const [HyperSelectItem(value: 1, label: 'One')],
                value: null,
                onChanged: (_) {},
              ),
              HyperDateField(
                labelText: 'Due',
                value: DateTime(2026, 11, 20),
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    TextAlign of(String words) => tester
        .widget<RichText>(
          find.descendant(
            of: find.textContaining(words),
            matching: find.byType(RichText),
            matchRoot: true,
          ),
        )
        .textAlign;
    expect(of('Some words'), TextAlign.center);
    for (final words in ['River walk', 'Notes', 'Choose', '2026']) {
      expect(of(words), TextAlign.start, reason: words);
    }
  });
}
