// A long hint stays in an empty text field.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/hint.dart';

void main() {
  testHint(
    app: (home) => ComicApp(home: home),
    field: (hint, minLines, maxLines) => maxLines == null
        ? null
        : ComicTextField(
            hintText: hint,
            minLines: minLines,
            maxLines: maxLines,
          ),
  );
}
