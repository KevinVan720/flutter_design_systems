// The outline an app gives a part is drawn as given: one with round ends of 6 at most
// (RawCornerScale.fullMaxRadius) has none rounder.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCorner, RawCornerScale;
import 'package:ui_core_test/round_ends.dart';

void _tap() {}

Widget _app(double? most, Widget home) {
  final round = TermStyle(
    shape: WidgetStatePropertyAll(
      RawCornerScale(fullMaxRadius: most).border(RawCorner.full),
    ),
  );
  return TermApp(
    key: UniqueKey(),
    theme: TermThemeData.light().copyWith(
      filledButtonStyle: round,
      tagStyle: round,
    ),
    home: Align(alignment: Alignment.topLeft, child: home),
  );
}

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a button': () =>
          const TermButton.filled(label: Text('Send'), onPressed: _tap),
      'a tag': () => const TermTag(label: Text('Saved')),
    },
    always: {},
  );
}
