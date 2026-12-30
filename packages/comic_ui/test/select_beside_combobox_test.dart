import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/select_beside_combobox.dart';

/// A combobox's list and a tag input's are a select's: the same rows at the same
/// place, their value, the pointer's row and the keys' marked alike.
void main() {
  testSelectBesideCombobox(
    // Without the lift of a focused field: a combobox's list goes along with it,
    // two pixels to the start of where a select's stands.
    app: (brightness, home) => ComicApp(
      theme: ComicThemeData.offset(brightness)
          .copyWith(focusForm: ComicFocusForm.ring),
      home: home,
    ),
    select: (options, value) => ComicSelect<String>(
      options: [for (final o in options) ComicSelectOption(o, o)],
      value: value,
      onChanged: (_) {},
    ),
    combobox: (options, value) => ComicCombobox<String>(
      options: options,
      initialValue: value,
      onSelected: (_) {},
    ),
    tagInput: (options) => ComicMultiSelect<String>(
      options: options,
      values: const [],
      onChanged: (_) {},
    ),
  );
}
