import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

/// The whole well of a field with tags takes a press, as a text field's does.
void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets("a press at a tag field's edge opens its list, with a "
        '${kind.name}', (tester) async {
      await tester.pumpWidget(
        FrostedApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              child: FrostedMultiSelect<String>(
                labelText: 'Colours',
                options: const ['Amber', 'Birch', 'Coral'],
                values: const ['Birch'],
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Coral'), findsNothing);
      await tester.tapAt(
        Offset(314, tester.getCenter(find.text('Birch')).dy),
        kind: kind,
      );
      await tester.pumpAndSettle();
      expect(find.text('Coral'), findsOneWidget);
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }
}
