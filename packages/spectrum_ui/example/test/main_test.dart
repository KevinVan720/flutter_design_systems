import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui_example/main.dart';

void main() {
  testWidgets('the example saves, and asks before it deletes', (tester) async {
    await tester.pumpWidget(const Example());
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('The film is saved'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete the film?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete the film?'), findsNothing);
    expect(find.byType(SpectrumPicker<String>), findsOneWidget);
  });
}
