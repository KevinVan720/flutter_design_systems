import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';

/// The whole face of a field with tags takes a press, as it answers a pointer.
void main() {
  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a press beside the tags opens the list, with a ${kind.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        ComicApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 320,
              child: ComicMultiSelect<String>(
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
        Offset(300, tester.getCenter(find.text('Birch')).dy),
        kind: kind,
      );
      await tester.pumpAndSettle();
      expect(find.text('Coral'), findsOneWidget);
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }
}
