// A menu's row shows its entry's labelWidget, as a menu bar's and a context
// menu's rows do; a screen reader hears the label.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  testWidgets('a row shows its labelWidget', (tester) async {
    await tester.pumpWidget(
      StreamlineApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: StreamlineMenu(
            entries: [
              StreamlineMenuEntry(
                label: 'Rename',
                labelWidget: const Text('Rename it'),
                onPressed: () {},
              ),
            ],
            builder: (context, anchor) => GestureDetector(
              onTap: anchor.toggle,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox(width: 60, height: 40),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(30, 20));
    await tester.pumpAndSettle();
    expect(find.text('Rename it'), findsOneWidget);
    expect(find.text('Rename'), findsNothing);
    expect(find.bySemanticsLabel('Rename'), findsOneWidget);
  });
}
