// The arrow keys go on from a select's value, however its list was opened.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => RetroDesktopApp(home: home),
  select: (options, value, onChanged) => RetroDesktopSelect<String>(
    options: [for (final o in options) RetroDesktopOption(o, o)],
    value: value,
    onChanged: onChanged,
  ),
);
