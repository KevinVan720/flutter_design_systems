// An app without any corners: what stands inside a frame takes a little less than
// the frame's corner, and never less than none. Below none a surface can't be drawn.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadSora);

  testWidgets('no corner is below none', (tester) async {
    final theme = HologramThemeData.dark().copyWith(
      controlRadius: 0,
      panelRadius: 0,
    );
    await tester.pumpWidget(
      HologramApp(
        theme: theme,
        darkTheme: theme,
        home: Stack(
          children: [
            Center(
              child: SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    HologramSegmentedButton<int>(
                      options: const [
                        HologramToggleOption(value: 1, label: 'Day'),
                        HologramToggleOption(value: 2, label: 'Week'),
                      ],
                      value: 1,
                      onChanged: (_) {},
                    ),
                    HologramFileUpload(
                      onPressed: () {},
                      buttonLabel: const Text('Add files'),
                    ),
                    const HologramPanel(child: Text('A panel')),
                  ],
                ),
              ),
            ),
            HologramTextContextMenu(
              anchors: const TextSelectionToolbarAnchors(
                primaryAnchor: Offset(300, 120),
              ),
              buttonItems: [
                ContextMenuButtonItem(label: 'Copy', onPressed: () {}),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Copy'), findsOne);
    for (final surface in tester.widgetList<HologramSurface>(
      find.byType(HologramSurface),
    )) {
      expect(surface.radius ?? 0, greaterThanOrEqualTo(0), reason: '$surface');
    }
  });
}
