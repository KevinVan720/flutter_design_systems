// A message that grows at the foot of a page stays whole in view, with the
// button that sends it.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/message_in_view.dart';

void main() {
  testMessageInView(
    app: (child) => Fluent2App(home: child),
    messageFields: {
      for (final style in Fluent2ComposerAppearance.values)
        'composer, ${style.name}': (words) =>
            Fluent2Composer(controller: words, style: style, onSend: (_) {}),
    },
  );
}
