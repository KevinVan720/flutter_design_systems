// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => ExpressiveApp(home: child),
    messageFields: {
      'text area': (words) =>
          ExpressiveTextArea(controller: words, minLines: 1, maxLines: 6),
    },
  );
}
