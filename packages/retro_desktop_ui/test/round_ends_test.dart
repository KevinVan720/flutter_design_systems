// The outline an app gives the look's buttons is drawn as given: one with round ends of 6 at most
// (RawCornerScale.fullMaxRadius) has none rounder.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCornerScale;
import 'package:ui_core_test/round_ends.dart';

void _tap() {}

Widget _app(double? most, Widget home) => RetroDesktopApp(
  key: UniqueKey(),
  theme: RetroDesktopThemeData.classic().copyWith(
    shapes: RetroDesktopShapes.platinum.copyWith(
      button: RawCornerScale(fullMaxRadius: most).border(RawCorner.full),
    ),
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a button': () => const RetroDesktopButton(Text('Send'), onPressed: _tap),
    },
    always: {},
  );
}
