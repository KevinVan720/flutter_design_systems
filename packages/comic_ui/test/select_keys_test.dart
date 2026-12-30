// The arrow keys go on from a select's value, however its list was opened.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/select_keys.dart';

void main() => testSelectKeys(
  app: (home) => ComicApp(home: home),
  select: (options, value, onChanged) => ComicSelect<String>(
    options: [for (final o in options) ComicSelectOption(o, o)],
    value: value,
    onChanged: onChanged,
  ),
);
