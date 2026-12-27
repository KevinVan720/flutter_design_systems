import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

/// A mark of the app's own before a row's words, in a box of a given width:
/// the words wrap in the room it leaves, and none of them is cut.
void main() {
  testWidgets('words wrap beside a lead in a box', (tester) async {
    await tester.pumpWidget(
      TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 360,
            child: Builder(
              builder: (context) => TermListTile(
                leading: SizedBox(
                  width: context.termGrid.cols(4),
                  child: const ColoredBox(color: Color(0xFF000000)),
                ),
                title: const Text('Leo Silva'),
                // As wide as the row without its lead.
                subtitle: const Text('research and text, 22 hours this week'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('research and text, 22 hours this'), findsOne);
    expect(find.text('week'), findsOne);
  });
}
