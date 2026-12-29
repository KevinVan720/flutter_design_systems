import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

void main() {
  testWidgets(
    'any widget can be the icon of a status view, in the size and the '
    'colour of its own',
    (tester) async {
      for (final compact in [false, true]) {
        late IconThemeData given;
        await show(
          tester,
          NothingStatusView(
            title: const Text('No projects yet'),
            tone: NothingTone.danger,
            compact: compact,
            icon: Builder(
              builder: (context) {
                given = IconTheme.of(context);
                return SizedBox.square(dimension: given.size);
              },
            ),
          ),
        );
        final app = (size: given.size, color: given.color);
        // The tone's own is drawn with the same.
        await show(
          tester,
          NothingStatusView(
            title: const Text('No projects yet'),
            tone: NothingTone.danger,
            compact: compact,
          ),
        );
        final own = find.byType(NothingIcon);
        expect(own, findsOneWidget);
        expect(tester.getSize(own).height, app.size);
        expect(IconTheme.of(tester.element(own)).color, app.color);
      }
    },
  );
}
