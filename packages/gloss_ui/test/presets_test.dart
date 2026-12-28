// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

import '../example/lib/presets/porcelain.dart';

void main() {
  for (final edition in PorcelainEdition.values) {
    for (final mode in Brightness.values) {
      for (final width in const [402.0, 1440.0]) {
        testWidgets(
          '${edition.name} at ${width.toInt()} by ${mode.name} builds',
          (tester) async {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final theme = porcelainEdition(edition, mode);
            await tester.pumpWidget(
              GlossApp(
                theme: theme,
                darkTheme: theme,
                brightness: mode,
                home: Center(
                  child: GlossButton.filled(
                    child: const Text('Save'),
                    onPressed: () {},
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('Save'), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
