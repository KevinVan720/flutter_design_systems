// The arrow keys go on from a select's value, however its list was opened.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => PixelApp(home: home),
  select: (options, value, onChanged) => PixelSelect<String>(
    items: [for (final o in options) PixelSelectItem(value: o, label: o)],
    value: value,
    onChanged: onChanged,
  ),
);
